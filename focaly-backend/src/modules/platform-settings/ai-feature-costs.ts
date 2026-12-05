/**
 * Everything that can cost coins. `audio_surcharge` is not a feature on its
 * own: it is added on top of a feature's cost when the source is an audio file.
 */
export const AI_FEATURES = [
  'study_pack',
  'exam_questions',
  'quiz',
  'explain',
  'solve',
  'audio_surcharge',
] as const;

export type AiFeature = (typeof AI_FEATURES)[number];

export type AiFeatureCosts = Record<AiFeature, number>;

/** Starting prices until an admin sets their own. */
export const DEFAULT_AI_FEATURE_COSTS: AiFeatureCosts = {
  study_pack: 5,
  exam_questions: 3,
  quiz: 3,
  explain: 2,
  solve: 2,
  audio_surcharge: 3,
};

export const MAX_AI_FEATURE_COST = 10_000;

export function isAiFeature(value: string): value is AiFeature {
  return (AI_FEATURES as readonly string[]).includes(value);
}

/** Fills gaps from the defaults and drops anything that is not a valid cost. */
export function resolveAiFeatureCosts(stored: Record<string, unknown> | null | undefined) {
  const costs = { ...DEFAULT_AI_FEATURE_COSTS };
  for (const feature of AI_FEATURES) {
    const value = stored?.[feature];
    if (typeof value === 'number' && Number.isInteger(value) && value >= 0) {
      costs[feature] = Math.min(value, MAX_AI_FEATURE_COST);
    }
  }
  return costs;
}
