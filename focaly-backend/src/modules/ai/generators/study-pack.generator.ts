import {
  buildStudyPackInstruction,
  parseStudyPack,
  StudyConfig,
  studyConfigFor,
} from '../prompts/study-pack.prompt';

import { GenerationInput, GenerationResult, isRetryable } from './generator.types';

/** Summary + flashcards + practice questions. Retries once with a shorter pack. */
export async function generateStudyPack(input: GenerationInput): Promise<GenerationResult> {
  const configs: StudyConfig[] = [studyConfigFor(input.detailLevel)];
  if ((input.detailLevel ?? 'medium').toLowerCase() !== 'short') {
    configs.push(studyConfigFor('short'));
  }

  let lastError: Error | null = null;
  for (const config of configs) {
    try {
      const result = await input.gemini.generate({
        apiKey: input.apiKey,
        model: input.model,
        systemPrompt: input.systemPrompt,
        instruction: buildStudyPackInstruction(input.prompt, config),
        sources: input.sources,
        temperature: input.temperature,
        json: true,
      });
      const pack = parseStudyPack(result.text, config);
      return {
        artifacts: [
          { kind: 'summary', content: { text: pack.summary } },
          { kind: 'flashcards', content: { cards: pack.flashcards } },
          { kind: 'questions', content: { questions: pack.questions } },
        ],
        tokensIn: result.tokensIn,
        tokensOut: result.tokensOut,
      };
    } catch (error) {
      lastError = error instanceof Error ? error : new Error('Study pack generation failed.');
      if (!isRetryable(lastError)) throw lastError;
    }
  }
  throw lastError ?? new Error('Study pack generation failed.');
}
