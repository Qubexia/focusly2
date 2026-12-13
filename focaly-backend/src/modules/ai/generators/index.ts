import { AiJobType } from '../ai-job-types';

import { generateExamQuestions } from './exam-questions.generator';
import { generateExplanation, generateSolution } from './explain.generator';
import { Generator } from './generator.types';
import { generateQuiz } from './quiz.generator';
import { generateStudyPack } from './study-pack.generator';

export const GENERATORS: Record<AiJobType, Generator> = {
  study_pack: generateStudyPack,
  exam_questions: generateExamQuestions,
  quiz: generateQuiz,
  explain: generateExplanation,
  solve: generateSolution,
};

export * from './generator.types';
