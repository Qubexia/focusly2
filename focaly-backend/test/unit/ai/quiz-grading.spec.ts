import { gradeQuiz, hideQuizAnswers } from '../../../src/modules/ai/quiz/quiz-grading';

const questions = [
  { options: ['a', 'b', 'c', 'd'], correctIndex: 1, explanation: 'e1' },
  { options: ['a', 'b', 'c', 'd'], correctIndex: 3, explanation: 'e2' },
  { options: ['a', 'b'], correctIndex: 0 },
];

describe('quiz grading', () => {
  it('scores correct, wrong and skipped answers', () => {
    const grade = gradeQuiz(questions, [1, 0, -1]);
    expect(grade).toMatchObject({ score: 1, total: 3, percent: 33 });
    expect(grade.results.map((r) => [r.selectedIndex, r.isCorrect])).toEqual([
      [1, true],
      [0, false],
      [null, false],
    ]);
    expect(grade.results[1]).toMatchObject({ correctIndex: 3, explanation: 'e2' });
  });

  it('treats missing, fractional and out-of-range answers as unanswered', () => {
    const grade = gradeQuiz(questions, [1.5, 9]);
    expect(grade.score).toBe(0);
    expect(grade.results.every((r) => r.selectedIndex === null)).toBe(true);
  });

  it('gives full marks for all correct and ignores extra answers', () => {
    expect(gradeQuiz(questions, [1, 3, 0, 2, 2])).toMatchObject({ score: 3, percent: 100 });
  });

  it('handles an empty quiz', () => {
    expect(gradeQuiz([], [])).toMatchObject({ score: 0, total: 0, percent: 0 });
  });

  it('hides answers and explanations from the student view', () => {
    const hidden = hideQuizAnswers({
      title: 'T',
      questions: [{ question: 'q', options: ['a', 'b'], correctIndex: 1, explanation: 'x' }],
    });
    expect(hidden).toEqual({ title: 'T', questions: [{ question: 'q', options: ['a', 'b'] }] });
  });
});
