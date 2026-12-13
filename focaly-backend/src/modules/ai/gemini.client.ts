import { Logger } from '@nestjs/common';

const API_ROOT = 'https://generativelanguage.googleapis.com';

/** Above this many raw bytes of attachments, files go through the Files API. */
const INLINE_LIMIT_BYTES = 14 * 1024 * 1024;

export interface GeminiSource {
  mime: string;
  data: Buffer;
}

export interface GeminiRequest {
  apiKey: string;
  model: string;
  systemPrompt: string;
  instruction: string;
  sources: GeminiSource[];
  temperature: number;
  json: boolean;
  maxOutputTokens?: number;
}

export interface GeminiResult {
  text: string;
  finishReason: string;
  tokensIn?: number;
  tokensOut?: number;
}

/** Calls Gemini generateContent with text, PDFs, images and audio in one turn. */
export class GeminiClient {
  private readonly logger = new Logger(GeminiClient.name);

  async generate(req: GeminiRequest): Promise<GeminiResult> {
    const totalBytes = req.sources.reduce((sum, source) => sum + source.data.length, 0);
    const useFilesApi = totalBytes > INLINE_LIMIT_BYTES;

    const mediaParts: unknown[] = [];
    for (const source of req.sources) {
      if (useFilesApi) {
        const uri = await this.uploadFile(req.apiKey, source);
        mediaParts.push({ file_data: { mime_type: source.mime, file_uri: uri } });
      } else {
        mediaParts.push({
          inline_data: { mime_type: source.mime, data: source.data.toString('base64') },
        });
      }
    }

    const body = {
      systemInstruction: { parts: [{ text: req.systemPrompt }] },
      contents: [{ role: 'user', parts: [...mediaParts, { text: req.instruction }] }],
      generationConfig: {
        temperature: req.temperature,
        maxOutputTokens: req.maxOutputTokens ?? 16_384,
        ...(req.json ? { responseMimeType: 'application/json' } : {}),
      },
    };

    const url = `${API_ROOT}/v1beta/models/${encodeURIComponent(req.model)}:generateContent`;
    const res = await this.postWithRetry(url, req.apiKey, body);

    const json = (await res.json()) as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string; thought?: boolean }> };
        finishReason?: string;
      }>;
      promptFeedback?: { blockReason?: string };
      usageMetadata?: { promptTokenCount?: number; candidatesTokenCount?: number };
    };

    if (json.promptFeedback?.blockReason) {
      throw new Error(`The AI refused this material (${json.promptFeedback.blockReason}).`);
    }

    const candidate = json.candidates?.[0];
    const text =
      candidate?.content?.parts
        ?.filter((part) => !part.thought)
        .map((part) => part.text ?? '')
        .join('')
        .trim() ?? '';

    if (text.length === 0) {
      throw new Error('The AI returned an empty response.');
    }

    return {
      text,
      finishReason: candidate?.finishReason ?? '',
      tokensIn: json.usageMetadata?.promptTokenCount,
      tokensOut: json.usageMetadata?.candidatesTokenCount,
    };
  }

  private async postWithRetry(url: string, apiKey: string, body: unknown): Promise<Response> {
    const maxAttempts = 3;
    let res: Response | null = null;
    for (let attempt = 0; attempt < maxAttempts; attempt++) {
      res = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'x-goog-api-key': apiKey },
        body: JSON.stringify(body),
      });
      if (res.ok || (res.status !== 503 && res.status !== 429 && res.status !== 500)) {
        break;
      }
      if (attempt < maxAttempts - 1) {
        this.logger.warn(`Gemini ${res.status}, retrying (${attempt + 1}/${maxAttempts - 1})`);
        await new Promise((resolve) => setTimeout(resolve, (attempt + 1) * 2000));
      }
    }

    if (!res!.ok) {
      const detail = await res!.text();
      throw new Error(`Gemini request failed (${res!.status}): ${detail.slice(0, 300)}`);
    }
    return res!;
  }

  /** Resumable upload to the Gemini Files API; resolves once the file is ACTIVE. */
  private async uploadFile(apiKey: string, source: GeminiSource): Promise<string> {
    const start = await fetch(`${API_ROOT}/upload/v1beta/files`, {
      method: 'POST',
      headers: {
        'x-goog-api-key': apiKey,
        'X-Goog-Upload-Protocol': 'resumable',
        'X-Goog-Upload-Command': 'start',
        'X-Goog-Upload-Header-Content-Length': String(source.data.length),
        'X-Goog-Upload-Header-Content-Type': source.mime,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ file: { display_name: `zakerly-${Date.now()}` } }),
    });
    const uploadUrl = start.headers.get('x-goog-upload-url');
    if (!start.ok || !uploadUrl) {
      throw new Error(`Gemini file upload could not start (${start.status}).`);
    }

    const upload = await fetch(uploadUrl, {
      method: 'POST',
      headers: {
        'Content-Length': String(source.data.length),
        'X-Goog-Upload-Offset': '0',
        'X-Goog-Upload-Command': 'upload, finalize',
      },
      body: new Uint8Array(source.data),
    });
    if (!upload.ok) {
      throw new Error(`Gemini file upload failed (${upload.status}).`);
    }
    const info = (await upload.json()) as {
      file?: { name?: string; uri?: string; state?: string };
    };
    const name = info.file?.name;
    const uri = info.file?.uri;
    if (!name || !uri) {
      throw new Error('Gemini file upload returned no file.');
    }

    // Audio and video are processed before they can be used.
    let state = info.file?.state ?? 'ACTIVE';
    for (let i = 0; state === 'PROCESSING' && i < 30; i++) {
      await new Promise((resolve) => setTimeout(resolve, 2000));
      const poll = await fetch(`${API_ROOT}/v1beta/${name}`, {
        headers: { 'x-goog-api-key': apiKey },
      });
      const polled = (await poll.json()) as { state?: string };
      state = polled.state ?? 'FAILED';
    }
    if (state !== 'ACTIVE') {
      throw new Error(`Gemini could not process the file (${state}).`);
    }
    return uri;
  }
}
