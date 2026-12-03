/** Ledger key for the coins an AI job took — also what its refund is keyed on. */
export function aiSpendKey(jobId: string): string {
  return `ai:${jobId}`;
}
