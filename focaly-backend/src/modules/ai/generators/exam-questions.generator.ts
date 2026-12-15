import { buildExamInstruction, parseExam } from '../prompts/exam-questions.prompt';
import { clampCount } from '../prompts/shared';

import { GenerationInput, GenerationResult, isRetryable } from './generator.types';

export const EXAM_DEFAULT_COUNT = 10;
export const EXAM_MAX_COUNT = 25;

/** Exam-style questions with model answers. */
export async function generateExamQuestions(input: GenerationInput): Promise<GenerationResult> {
  const count = clampCount(input.questionCount, EXAM_DEFAULT_COUNT, 3, EXAM_MAX_COUNT);
  let lastError: Error | null = null;
  for (let attempt = 0; attempt < 2; attempt++) {
    try {
      const result = await input.gemini.generate({
        apiKey: input.apiKey,
        model: input.model,
        systemPrompt: input.systemPrompt,
        instruction: buildExamInstruction(input.prompt, count),
        sources: input.sources,
        temperature: input.temperature,
        json: true,
      });
      const exam = parseExam(result.text, count);
      return {
        artifacts: [
          { kind: 'exam_questions', content: { title: exam.title, questions: exam.questions } },
        ],
        tokensIn: result.tokensIn,
        tokensOut: result.tokensOut,
      };
    } catch (error) {
      lastError = error instanceof Error ? error : new Error('Exam generation failed.');
      if (!isRetryable(lastError)) throw lastError;
    }
  }
  throw lastError ?? new Error('Exam generation failed.');
}
