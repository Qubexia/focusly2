import { resolveSourceMime } from '../../../src/modules/ai/ai-job-types';
import { parseModelJson, salvageTruncatedJson } from '../../../src/modules/ai/ai-json.util';
import { splitTitle } from '../../../src/modules/ai/generators/explain.generator';
import { parseExam } from '../../../src/modules/ai/prompts/exam-questions.prompt';
import { parseMarkdown } from '../../../src/modules/ai/prompts/explain.prompt';
import { parseQuiz, shuffleOptions } from '../../../src/modules/ai/prompts/quiz.prompt';
import { parseStudyPack, studyConfigFor } from '../../../src/modules/ai/prompts/study-pack.prompt';

const identity = (): number => 0.999; // keeps option order unchanged

describe('quiz parsing', () => {
  it('keeps well-formed questions and their correct option', () => {
    const quiz = parseQuiz(
      JSON.stringify({
        title: 'Newton',
        questions: [
          {
            question: 'F = ?',
            options: ['ma', 'mv', 'm/a', 'a/m'],
            correctIndex: 0,
            explanation: 'Second law',
          },
        ],
      }),
      10,
      identity,
    );
    expect(quiz.title).toBe('Newton');
    expect(quiz.questions).toHaveLength(1);
    expect(quiz.questions[0]!.options[quiz.questions[0]!.correctIndex]).toBe('ma');
  });

  it('accepts a letter or the option text as the answer', () => {
    const quiz = parseQuiz(
      JSON.stringify({
        questions: [
          { question: 'Q1', options: ['a1', 'b1', 'c1', 'd1'], answer: 'C' },
          { question: 'Q2', options: ['x', 'y', 'z', 'w'], answer: 'w' },
        ],
      }),
      10,
      identity,
    );
    expect(quiz.questions.map((q) => q.options[q.correctIndex])).toEqual(['c1', 'w']);
  });

  it('drops questions with duplicate options or an out-of-range answer', () => {
    const quiz = parseQuiz(
      JSON.stringify({
        questions: [
          { question: 'dup', options: ['a', 'a', 'b', 'c'], correctIndex: 0 },
          { question: 'range', options: ['a', 'b', 'c', 'd'], correctIndex: 7 },
          { question: 'one option', options: ['a'], correctIndex: 0 },
          { question: 'ok', options: ['a', 'b', 'c', 'd'], correctIndex: '2' },
        ],
      }),
      10,
      identity,
    );
    expect(quiz.questions.map((q) => q.question)).toEqual(['ok']);
  });

  it('salvages the complete questions from a truncated response', () => {
    const raw =
      '```json\n{"title":"T","questions":[{"question":"Q1","options":["a","b","c","d"],"correctIndex":1,"explanation":"e"},{"question":"Q2","options":["a","b"';
    const quiz = parseQuiz(raw, 10, identity);
    expect(quiz.questions).toHaveLength(1);
    expect(quiz.questions[0]!.question).toBe('Q1');
  });

  it('respects the requested maximum', () => {
    const questions = Array.from({ length: 8 }, (_, i) => ({
      question: `Q${i}`,
      options: ['a', 'b', 'c', 'd'],
      correctIndex: 0,
    }));
    expect(parseQuiz(JSON.stringify({ questions }), 5).questions).toHaveLength(5);
  });

  it('throws when nothing usable came back', () => {
    expect(() => parseQuiz('{"questions":[]}', 10)).toThrow(/no usable quiz/);
    expect(() => parseQuiz('not json at all', 10)).toThrow(/invalid JSON/);
  });

  it('shuffling always keeps the correct answer under correctIndex', () => {
    const question = {
      question: 'q',
      options: ['right', 'w1', 'w2', 'w3'],
      correctIndex: 0,
      explanation: '',
    };
    for (let i = 0; i < 50; i++) {
      const shuffled = shuffleOptions(question);
      expect(shuffled.options[shuffled.correctIndex]).toBe('right');
      expect([...shuffled.options].sort()).toEqual([...question.options].sort());
    }
  });
});

describe('exam parsing', () => {
  it('normalises types and drops incomplete questions', () => {
    const exam = parseExam(
      JSON.stringify({
        title: 'Final',
        questions: [
          { type: 'mcq', question: 'Q1', options: ['a', 'b', 'c', 'd'], answer: 'b' },
          { type: 'true_false', question: 'Q2', options: ['صح', 'خطأ'], answer: 'صح' },
          { type: 'mcq', question: 'Q3', options: [], answer: 'x' },
          { type: 'weird', question: 'Q4', answer: 'y' },
          { type: 'essay', question: 'Q5', answer: '' },
        ],
      }),
      10,
    );
    expect(exam.questions.map((q) => [q.question, q.type])).toEqual([
      ['Q1', 'mcq'],
      ['Q2', 'true_false'],
      ['Q3', 'short_answer'],
      ['Q4', 'short_answer'],
    ]);
    expect(exam.questions[2]!.options).toEqual([]);
  });
});

describe('study pack parsing', () => {
  it('trims to the configured size and rejects an empty pack', () => {
    const config = studyConfigFor('short');
    const pack = parseStudyPack(
      JSON.stringify({
        summary: 'x'.repeat(5000),
        flashcards: [
          { front: 'f', back: 'b' },
          { front: '', back: 'b' },
        ],
        questions: [{ question: 'q', answer: 'a' }],
      }),
      config,
    );
    expect(pack.summary).toHaveLength(config.summaryMaxChars);
    expect(pack.flashcards).toHaveLength(1);
    expect(() => parseStudyPack('{"summary":"","flashcards":[],"questions":[]}', config)).toThrow();
  });
});

describe('markdown answers', () => {
  it('unwraps a fenced document and splits the title', () => {
    const text = parseMarkdown('```markdown\n# Newton\n\n## Step 1\n$F=ma$\n```');
    expect(splitTitle(text)).toEqual({ title: 'Newton', markdown: '## Step 1\n$F=ma$' });
  });

  it('keeps a document without a title as is', () => {
    expect(splitTitle('Just text')).toEqual({ title: '', markdown: 'Just text' });
  });
});

describe('JSON salvage', () => {
  it('closes brackets in the order they were opened', () => {
    const fixed = salvageTruncatedJson('{"a":[{"b":1},{"c":"unfinished');
    expect(JSON.parse(fixed)).toEqual({ a: [{ b: 1 }] });
  });

  it('wraps a bare array', () => {
    expect(parseModelJson('[1,2]')).toEqual({ items: [1, 2] });
  });
});

describe('upload type detection', () => {
  it('maps declared types and falls back to the extension', () => {
    expect(resolveSourceMime('audio/x-m4a', 'a.m4a')).toEqual({ mime: 'audio/mp4', kind: 'audio' });
    expect(resolveSourceMime('application/octet-stream', 'lecture.MP3')).toEqual({
      mime: 'audio/mpeg',
      kind: 'audio',
    });
    expect(resolveSourceMime('image/jpg', 'x')).toEqual({ mime: 'image/jpeg', kind: 'image' });
    expect(resolveSourceMime('application/pdf', 'x.pdf')).toEqual({
      mime: 'application/pdf',
      kind: 'pdf',
    });
    expect(resolveSourceMime('video/mp4', 'clip.mov')).toBeNull();
  });
});
