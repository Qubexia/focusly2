import { AiArtifactKind } from '../ai-job-types';
import { GeminiClient, GeminiSource } from '../gemini.client';
import { PromptContext } from '../prompts/shared';

export interface GenerationInput {
  gemini: GeminiClient;
  apiKey: string;
  model: string;
  temperature: number;
  systemPrompt: string;
  sources: GeminiSource[];
  prompt: PromptContext;
  detailLevel: string | null;
  questionCount: number | null;
}

export interface GeneratedArtifact {
  kind: AiArtifactKind;
  content: Record<string, unknown>;
}

export interface GenerationResult {
  artifacts: GeneratedArtifact[];
  tokensIn?: number;
  tokensOut?: number;
}

export type Generator = (input: GenerationInput) => Promise<GenerationResult>;

/** Errors worth one more try with a smaller ask. */
export function isRetryable(error: Error): boolean {
  const msg = error.message;
  return (
    msg.includes('(503)') ||
    msg.includes('UNAVAILABLE') ||
    msg.includes('empty response') ||
    msg.includes('invalid JSON') ||
    msg.includes('no usable')
  );
}
