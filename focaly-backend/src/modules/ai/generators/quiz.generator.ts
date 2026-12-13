import { buildQuizInstruction, parseQuiz } from '../prompts/quiz.prompt';
import { clampCount } from '../prompts/shared';

import { GenerationInput, GenerationResult, isRetryable } from './generator.types';

export const QUIZ_DEFAULT_COUNT = 10;
export const QUIZ_MAX_COUNT = 20;

/** Multiple-choice quiz; answers are kept server-side for grading. */
export async function generateQuiz(input: GenerationInput): Promise<GenerationResult> {
  const count = clampCount(input.questionCount, QUIZ_DEFAULT_COUNT, 3, QUIZ_MAX_COUNT);
  let lastError: Error | null = null;
  for (let attempt = 0; attempt < 2; attempt++) {
    try {
      const result = await input.gemini.generate({
        apiKey: input.apiKey,
        model: input.model,
        systemPrompt: input.systemPrompt,
        instruction: buildQuizInstruction(input.prompt, count),
        sources: input.sources,
        temperature: input.temperature,
        json: true,
      });
      const quiz = parseQuiz(result.text, count);
      return {
        artifacts: [{ kind: 'quiz', content: { title: quiz.title, questions: quiz.questions } }],
        tokensIn: result.tokensIn,
        tokensOut: result.tokensOut,
      };
    } catch (error) {
      lastError = error instanceof Error ? error : new Error('Quiz generation failed.');
      if (!isRetryable(lastError)) throw lastError;
    }
  }
  throw lastError ?? new Error('Quiz generation failed.');
}
