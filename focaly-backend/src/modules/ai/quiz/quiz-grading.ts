export interface GradableQuestion {
  options: string[];
  correctIndex: number;
  explanation?: string;
}

export interface GradedAnswer {
  questionIndex: number;
  selectedIndex: number | null;
  correctIndex: number;
  isCorrect: boolean;
  explanation: string;
}

export interface QuizGrade {
  score: number;
  total: number;
  percent: number;
  results: GradedAnswer[];
}

/**
 * Grades a quiz on the server. Unanswered or out-of-range answers count as
 * wrong; extra answers beyond the question count are ignored.
 */
export function gradeQuiz(
  questions: GradableQuestion[],
  answers: Array<number | null | undefined>,
): QuizGrade {
  const results = questions.map((question, questionIndex): GradedAnswer => {
    const raw = answers[questionIndex];
    const selectedIndex =
      typeof raw === 'number' && Number.isInteger(raw) && raw >= 0 && raw < question.options.length
        ? raw
        : null;
    return {
      questionIndex,
      selectedIndex,
      correctIndex: question.correctIndex,
      isCorrect: selectedIndex !== null && selectedIndex === question.correctIndex,
      explanation: question.explanation ?? '',
    };
  });

  const score = results.filter((result) => result.isCorrect).length;
  const total = questions.length;
  return { score, total, percent: total === 0 ? 0 : Math.round((score / total) * 100), results };
}

/** Quiz content as the student sees it before answering: no answers, no explanations. */
export function hideQuizAnswers(content: Record<string, unknown>): Record<string, unknown> {
  const questions = Array.isArray(content.questions) ? content.questions : [];
  return {
    ...content,
    questions: questions.map((entry) => {
      const { question, options } = (entry ?? {}) as Record<string, unknown>;
      return { question, options };
    }),
  };
}
