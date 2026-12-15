import { asText, parseModelJson } from '../ai-json.util';

import { contextBlock, languageInstruction, PromptContext } from './shared';

export interface StudyConfig {
  cards: number;
  questions: number;
  summaryMaxChars: number;
  summaryGuide: string;
}

export interface StudyPack {
  summary: string;
  flashcards: Array<{ front: string; back: string }>;
  questions: Array<{ question: string; answer: string }>;
}

/** Maps a requested detail level to concrete targets for the study pack. */
export function studyConfigFor(detailLevel: string | null | undefined): StudyConfig {
  switch ((detailLevel ?? 'medium').toLowerCase()) {
    case 'short':
      return {
        cards: 5,
        questions: 4,
        summaryMaxChars: 1500,
        summaryGuide: 'a concise overview of about 4–6 sentences capturing only the core ideas',
      };
    case 'long':
    case 'detailed':
      return {
        cards: 14,
        questions: 10,
        summaryMaxChars: 16000,
        summaryGuide:
          'a thorough, in-depth summary of several well-structured paragraphs that walks through every major section/topic in order, preserves important definitions, examples, formulas and conclusions, and uses short headings or bullet points where they improve clarity',
      };
    case 'medium':
    default:
      return {
        cards: 8,
        questions: 6,
        summaryMaxChars: 5000,
        summaryGuide:
          'a clear summary of about 2–4 well-developed paragraphs covering the main topics and the key supporting details',
      };
  }
}

export function buildStudyPackInstruction(ctx: PromptContext, config: StudyConfig): string {
  return `${contextBlock(ctx)}

Produce a study pack as a JSON object with exactly this schema:
{
  "summary": "string",
  "flashcards": [ { "front": "string", "back": "string" } ],
  "questions": [ { "question": "string", "answer": "string" } ]
}

Requirements:
- summary: ${config.summaryGuide}. Scale the depth and length to the material — a longer or denser document deserves a longer, richer summary. Structure it with short paragraphs separated by blank lines and, where helpful, simple "- " bullet lines. Use plain text only (no markdown symbols like **, ##, or backticks).
- flashcards: around ${config.cards} high-quality cards on the most important concepts (definitions, key facts, cause/effect, formulas). "front" is a clear question/prompt, "back" is a precise, self-contained answer.
- questions: around ${config.questions} exam-style practice questions, each with a correct and complete answer.
- ${languageInstruction(ctx.language, 'output (summary, flashcards, questions)')}
- Base everything ONLY on the provided material; never invent facts. If the material is short, still produce a useful pack at an appropriate (smaller) size.

Return ONLY the JSON object — no markdown code fences, no commentary.`;
}

export function parseStudyPack(raw: string, config: StudyConfig): StudyPack {
  const parsed = parseModelJson(raw);

  const summary = asText(parsed.summary).trim().slice(0, config.summaryMaxChars);
  const maxCards = config.cards + 4;
  const maxQuestions = config.questions + 4;

  const flashcards = Array.isArray(parsed.flashcards)
    ? parsed.flashcards
        .slice(0, maxCards)
        .map((item) => {
          const card = (item ?? {}) as Record<string, unknown>;
          return { front: asText(card.front).trim(), back: asText(card.back).trim() };
        })
        .filter((card) => card.front.length > 0 && card.back.length > 0)
    : [];

  const questions = Array.isArray(parsed.questions)
    ? parsed.questions
        .slice(0, maxQuestions)
        .map((item) => {
          const q = (item ?? {}) as Record<string, unknown>;
          return { question: asText(q.question).trim(), answer: asText(q.answer).trim() };
        })
        .filter((q) => q.question.length > 0 && q.answer.length > 0)
    : [];

  if (!summary && flashcards.length === 0 && questions.length === 0) {
    throw new Error('The AI returned no usable study content.');
  }
  return { summary, flashcards, questions };
}
