import { asText, parseModelJson } from '../ai-json.util';

import { contextBlock, languageInstruction, PromptContext } from './shared';

export interface QuizQuestion {
  question: string;
  options: string[];
  correctIndex: number;
  explanation: string;
}

export interface Quiz {
  title: string;
  questions: QuizQuestion[];
}

export function buildQuizInstruction(ctx: PromptContext, count: number): string {
  return `${contextBlock(ctx)}

Write a multiple-choice quiz that tests real understanding of the material, as a JSON object with exactly this schema:
{
  "title": "string",
  "questions": [
    { "question": "string", "options": ["string", "string", "string", "string"], "correctIndex": 0, "explanation": "string" }
  ]
}

Requirements:
- Exactly ${count} questions covering the most important ideas, from easy to harder.
- Each question has exactly 4 short, plausible, distinct options and exactly one correct option.
- "correctIndex" is the 0-based index of the correct option in "options".
- "explanation" says in one or two sentences why the correct option is right.
- Do not use "all of the above" or "none of the above".
- "title" is a short name for the quiz topic.
- ${languageInstruction(ctx.language, 'output (title, questions, options, explanations)')}
- Base everything ONLY on the provided material.

Return ONLY the JSON object — no markdown code fences, no commentary.`;
}

/** Turns the model's answer marker (index, letter or option text) into an index. */
function resolveCorrectIndex(item: Record<string, unknown>, options: string[]): number {
  const raw = item.correctIndex ?? item.correct_index ?? item.answerIndex;
  if (typeof raw === 'number' && Number.isInteger(raw)) return raw;
  if (typeof raw === 'string' && /^\d+$/.test(raw.trim())) return Number(raw.trim());

  const answer = asText(item.answer ?? item.correct ?? item.correctAnswer).trim();
  if (answer.length === 1 && /[a-f]/i.test(answer)) {
    return answer.toLowerCase().charCodeAt(0) - 97;
  }
  if (answer.length > 0) {
    return options.findIndex((option) => option.toLowerCase() === answer.toLowerCase());
  }
  return -1;
}

/** Fisher-Yates with an injectable random source (tests pass a fixed one). */
export function shuffleOptions(
  question: QuizQuestion,
  random: () => number = Math.random,
): QuizQuestion {
  const order = question.options.map((_, index) => index);
  for (let i = order.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1));
    const swap = order[i]!;
    order[i] = order[j]!;
    order[j] = swap;
  }
  return {
    ...question,
    options: order.map((index) => question.options[index]!),
    correctIndex: order.indexOf(question.correctIndex),
  };
}

/**
 * Keeps only well-formed questions: 2–6 distinct options and a correct index
 * that points at one of them. Options are reshuffled so the right answer is
 * not always in the same place.
 */
export function parseQuiz(raw: string, maxQuestions: number, random?: () => number): Quiz {
  const parsed = parseModelJson(raw);
  const list = Array.isArray(parsed.questions)
    ? parsed.questions
    : Array.isArray(parsed.items)
      ? parsed.items
      : [];

  const questions: QuizQuestion[] = [];
  for (const entry of list) {
    if (questions.length >= maxQuestions) break;
    const item = (entry ?? {}) as Record<string, unknown>;
    const question = asText(item.question).trim();
    const options = Array.isArray(item.options)
      ? item.options.map((option) => asText(option).trim()).filter((option) => option.length > 0)
      : [];
    const unique = new Set(options.map((option) => option.toLowerCase()));
    if (!question || options.length < 2 || options.length > 6 || unique.size !== options.length) {
      continue;
    }
    const correctIndex = resolveCorrectIndex(item, options);
    if (correctIndex < 0 || correctIndex >= options.length) {
      continue;
    }
    questions.push(
      shuffleOptions(
        { question, options, correctIndex, explanation: asText(item.explanation).trim() },
        random,
      ),
    );
  }

  if (questions.length === 0) {
    throw new Error('The AI returned no usable quiz questions.');
  }
  return { title: asText(parsed.title).trim().slice(0, 200), questions };
}
