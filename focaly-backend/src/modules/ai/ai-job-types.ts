/** Everything the AI studio can produce. Each type is also a priced coin feature. */
export const AI_JOB_TYPES = ['study_pack', 'exam_questions', 'quiz', 'explain', 'solve'] as const;

export type AiJobType = (typeof AI_JOB_TYPES)[number];

export function isAiJobType(value: unknown): value is AiJobType {
  return typeof value === 'string' && (AI_JOB_TYPES as readonly string[]).includes(value);
}

/** Artifact kinds a job of each type writes. */
export const ARTIFACT_KINDS = [
  'summary',
  'flashcards',
  'questions',
  'exam_questions',
  'quiz',
  'explanation',
  'solution',
] as const;

export type AiArtifactKind = (typeof ARTIFACT_KINDS)[number];

/** Source files accepted by POST /ai/files, grouped by how the model reads them. */
export type AiSourceKind = 'pdf' | 'image' | 'audio';

const MIME_KINDS: Record<string, AiSourceKind> = {
  'application/pdf': 'pdf',
  'image/jpeg': 'image',
  'image/jpg': 'image',
  'image/png': 'image',
  'image/webp': 'image',
  'image/heic': 'image',
  'image/heif': 'image',
  'audio/mpeg': 'audio',
  'audio/mp3': 'audio',
  'audio/mp4': 'audio',
  'audio/m4a': 'audio',
  'audio/x-m4a': 'audio',
  'audio/aac': 'audio',
  'audio/wav': 'audio',
  'audio/x-wav': 'audio',
  'audio/wave': 'audio',
  'audio/ogg': 'audio',
  'audio/opus': 'audio',
  'audio/flac': 'audio',
  'audio/x-flac': 'audio',
};

const EXT_MIMES: Record<string, string> = {
  pdf: 'application/pdf',
  jpg: 'image/jpeg',
  jpeg: 'image/jpeg',
  png: 'image/png',
  webp: 'image/webp',
  heic: 'image/heic',
  heif: 'image/heif',
  mp3: 'audio/mpeg',
  m4a: 'audio/mp4',
  mp4: 'audio/mp4',
  aac: 'audio/aac',
  wav: 'audio/wav',
  ogg: 'audio/ogg',
  oga: 'audio/ogg',
  opus: 'audio/ogg',
  flac: 'audio/flac',
};

/**
 * Settles the content type of an upload. Phones often send a generic
 * `application/octet-stream`, so the file extension is the fallback.
 * Returns null for anything the AI cannot read.
 */
export function resolveSourceMime(
  mimetype: string | undefined,
  filename: string | undefined,
): { mime: string; kind: AiSourceKind } | null {
  const declared = ((mimetype ?? '').toLowerCase().split(';')[0] ?? '').trim();
  const declaredKind = MIME_KINDS[declared];
  if (declaredKind) {
    return { mime: normaliseMime(declared), kind: declaredKind };
  }
  const ext = (filename ?? '').toLowerCase().split('.').pop() ?? '';
  const byExt = EXT_MIMES[ext];
  const extKind = byExt ? MIME_KINDS[byExt] : undefined;
  if (byExt && extKind) {
    return { mime: byExt, kind: extKind };
  }
  return null;
}

/** The spelling Gemini expects for each accepted type. */
function normaliseMime(mime: string): string {
  switch (mime) {
    case 'image/jpg':
      return 'image/jpeg';
    case 'audio/mp3':
      return 'audio/mpeg';
    case 'audio/m4a':
    case 'audio/x-m4a':
      return 'audio/mp4';
    case 'audio/x-wav':
    case 'audio/wave':
      return 'audio/wav';
    case 'audio/opus':
      return 'audio/ogg';
    case 'audio/x-flac':
      return 'audio/flac';
    default:
      return mime;
  }
}

export function sourceKindOf(mime: string | undefined | null): AiSourceKind | null {
  return MIME_KINDS[(mime ?? '').toLowerCase()] ?? null;
}
