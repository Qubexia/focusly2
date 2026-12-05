import type { AiFeature, CoinTransactionType, PaymentEvent } from '@/types/api';

export const AI_FEATURE_LABELS: Record<AiFeature, { label: string; hint: string }> = {
  study_pack: { label: 'Study pack', hint: 'Summary, key points and flashcards from a file' },
  exam_questions: { label: 'Exam questions', hint: 'Likely exam questions from the material' },
  quiz: { label: 'Quiz', hint: 'Interactive quiz on a subject' },
  explain: { label: 'Explain', hint: 'Explain a lesson or concept' },
  solve: { label: 'Solve', hint: 'Step-by-step solution to a question' },
  audio_surcharge: { label: 'Audio surcharge', hint: 'Added on top when the input is audio' },
};

export const TRANSACTION_LABELS: Record<CoinTransactionType, string> = {
  purchase: 'Purchase',
  welcome: 'Welcome gift',
  grant: 'Grant',
  spend: 'Spent',
  refund: 'Refund',
  admin_adjust: 'Admin adjustment',
};

/** Signed coin amount for tables: "+100" / "−5". */
export function formatCoins(amount: number): string {
  const n = new Intl.NumberFormat().format(Math.abs(amount));
  if (amount > 0) return `+${n}`;
  if (amount < 0) return `−${n}`;
  return n;
}

/** What a payment bought: a coin package, or a legacy premium plan. */
export function purchasedItem(e: Pick<PaymentEvent, 'coins' | 'plan'>): string {
  if (e.coins) return `${new Intl.NumberFormat().format(e.coins)} coins`;
  return e.plan ? `Premium (${e.plan})` : '—';
}
