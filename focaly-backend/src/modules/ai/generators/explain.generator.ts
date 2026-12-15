import { AiArtifactKind } from '../ai-job-types';
import {
  buildExplainInstruction,
  buildSolveInstruction,
  parseMarkdown,
} from '../prompts/explain.prompt';

import { GenerationInput, GenerationResult, isRetryable } from './generator.types';

/** Pulls the "# Title" line off the top of the answer. */
export function splitTitle(markdown: string): { title: string; markdown: string } {
  const match = markdown.match(/^#\s+(.+)\n+/);
  if (!match || !match[1]) return { title: '', markdown };
  return { title: match[1].trim().slice(0, 200), markdown: markdown.slice(match[0].length).trim() };
}

async function generateMarkdown(
  input: GenerationInput,
  instruction: string,
  kind: AiArtifactKind,
): Promise<GenerationResult> {
  let lastError: Error | null = null;
  for (let attempt = 0; attempt < 2; attempt++) {
    try {
      const result = await input.gemini.generate({
        apiKey: input.apiKey,
        model: input.model,
        systemPrompt: input.systemPrompt,
        instruction,
        sources: input.sources,
        temperature: input.temperature,
        json: false,
      });
      const { title, markdown } = splitTitle(parseMarkdown(result.text));
      if (!markdown) throw new Error('The AI returned an empty answer.');
      return {
        artifacts: [
          {
            kind,
            content: {
              title,
              markdown,
              truncated: result.finishReason === 'MAX_TOKENS',
              question: input.prompt.userNote ?? '',
            },
          },
        ],
        tokensIn: result.tokensIn,
        tokensOut: result.tokensOut,
      };
    } catch (error) {
      lastError = error instanceof Error ? error : new Error('Generation failed.');
      if (!isRetryable(lastError) && !lastError.message.includes('empty answer')) throw lastError;
    }
  }
  throw lastError ?? new Error('Generation failed.');
}

export function generateExplanation(input: GenerationInput): Promise<GenerationResult> {
  return generateMarkdown(input, buildExplainInstruction(input.prompt), 'explanation');
}

export function generateSolution(input: GenerationInput): Promise<GenerationResult> {
  return generateMarkdown(input, buildSolveInstruction(input.prompt), 'solution');
}
