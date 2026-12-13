import { asText, parseModelJson } from '../ai-json.util';

import { contextBlock, languageInstruction, PromptContext } from './shared';

export type ExamQuestionType = 'mcq' | 'true_false' | 'short_answer' | 'essay';

export interface ExamQuestion {
  type: ExamQuestionType;
  question: string;
  options: string[];
  answer: string;
  explanation: string;
}

export interface ExamPaper {
  title: string;
  questions: ExamQuestion[];
}

const TYPES: ExamQuestionType[] = ['mcq', 'true_false', 'short_answer', 'essay'];

export function buildExamInstruction(ctx: PromptContext, count: number): string {
  return `${contextBlock(ctx)}

Act as a teacher writing a final exam on this material. Return a JSON object with exactly this schema:
{
  "title": "string",
  "questions": [
    { "type": "mcq | true_false | short_answer | essay", "question": "string", "options": ["string"], "answer": "string", "explanation": "string" }
  ]
}

Requirements:
- Exactly ${count} questions, the kind a teacher would really put in an exam on this material, from the most important topics.
- Mix the types: about half "mcq", some "true_false", some "short_answer", and at most two "essay".
- "mcq": exactly 4 distinct options; "answer" is the exact text of the correct option.
- "true_false": "options" is the two words for True and False in the output language; "answer" is one of them.
- "short_answer" and "essay": "options" is an empty array; "answer" is a model answer a teacher would accept.
- "explanation" briefly says why the answer is right (may be empty for essay).
- "title" is a short exam title.
- ${languageInstruction(ctx.language, 'output (title, questions, options, answers, explanations)')}
- Base everything ONLY on the provided material.

Return ONLY the JSON object — no markdown code fences, no commentary.`;
}

export function parseExam(raw: string, maxQuestions: number): ExamPaper {
  const parsed = parseModelJson(raw);
  const list = Array.isArray(parsed.questions)
    ? parsed.questions
    : Array.isArray(parsed.items)
      ? parsed.items
      : [];

  const questions: ExamQuestion[] = [];
  for (const entry of list) {
    if (questions.length >= maxQuestions) break;
    const item = (entry ?? {}) as Record<string, unknown>;
    const question = asText(item.question).trim();
    const answer = asText(item.answer).trim();
    if (!question || !answer) continue;

    const options = Array.isArray(item.options)
      ? item.options.map((option) => asText(option).trim()).filter((option) => option.length > 0)
      : [];
    const declared = asText(item.type).trim().toLowerCase() as ExamQuestionType;
    let type: ExamQuestionType = TYPES.includes(declared) ? declared : 'short_answer';
    if ((type === 'mcq' || type === 'true_false') && options.length < 2) {
      type = 'short_answer';
    }

    questions.push({
      type,
      question,
      options: type === 'mcq' || type === 'true_false' ? options.slice(0, 6) : [],
      answer,
      explanation: asText(item.explanation).trim(),
    });
  }

  if (questions.length === 0) {
    throw new Error('The AI returned no usable exam questions.');
  }
  return { title: asText(parsed.title).trim().slice(0, 200), questions };
}
