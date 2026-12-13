export interface Paginated<T> {
  items: T[];
  total: number;
  page: number;
  limit: number;
  pages: number;
}

export type Plan = 'free' | 'premium';
export type Role = 'user' | 'admin';

export interface AdminUser {
  id: string;
  email: string;
  name: string;
  avatarUrl: string | null;
  emailVerified: boolean;
  role: Role;
  plan: Plan;
  premiumUntil: string | null;
  totalPoints: number;
  coinBalance?: number;
  lastActiveAt: string | null;
  isDeleted: boolean;
  isBanned: boolean;
  bannedAt: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface UserActivity {
  focusMinutes: number;
  completedCycles: number;
  plannedItemsCompleted: number;
}

export interface AdminUserDetail extends AdminUser {
  subscription: Subscription | null;
  streak: { current: number; longest: number; points: number } | null;
  activeSessions: number;
  activity: UserActivity;
}

export interface Subscription {
  id: string;
  userId: string;
  provider: string;
  status: string;
  currentPeriodEnd: string | null;
  priceId: string | null;
  lastEventAt: string | null;
  createdAt: string;
  updatedAt: string;
  user?: { email?: string; name?: string; plan?: Plan; premiumUntil?: string | null };
}

export interface PaymentEvent {
  id: string;
  provider: string;
  eventId: string;
  providerTxId: string | null;
  userId: string | null;
  amountCents: number | null;
  currency: string | null;
  plan: string | null;
  packageId?: string | null;
  coins?: number | null;
  outcome: string | null;
  error: string | null;
  processedAt?: string | null;
  createdAt: string;
  user?: { email?: string; name?: string; plan?: Plan };
}

export interface PaymentDetail extends Omit<PaymentEvent, 'user'> {
  payload: Record<string, unknown>;
  user: { email: string; name: string; plan: Plan; premiumUntil: string | null } | null;
}

export interface RevenueBreakdownRow {
  key: string;
  grossCents: number;
  payments: number;
}

export interface RevenueReport {
  from: string;
  to: string;
  interval: 'day' | 'month';
  currency: string;
  grossCents: number;
  payments: number;
  paymentsAllCurrencies: number;
  averagePaymentCents: number;
  allTimeGrossCents: number;
  allTimePayments: number;
  byCurrency: RevenueBreakdownRow[];
  byProvider: RevenueBreakdownRow[];
  byPlan: RevenueBreakdownRow[];
  series: Array<{ period: string; grossCents: number; payments: number }>;
}

export interface AuditLogEntry {
  id: string;
  actor: 'user' | 'admin' | 'system' | 'webhook';
  eventType: string;
  userId: string | null;
  actorUserId: string | null;
  ip: string | null;
  userAgent: string | null;
  requestId: string | null;
  data: Record<string, unknown> | null;
  createdAt: string;
  subject?: { email?: string; name?: string };
  actorUser?: { email?: string; name?: string };
}

export interface SubscriptionDetail {
  user: { email: string; name: string; plan: Plan; premiumUntil: string | null };
  subscription: Subscription | null;
  events: PaymentEvent[];
}

export interface RevenueSummary {
  activeSubscriptions: number;
  subscriptionsByStatus: Record<string, number>;
  subscriptionsByProvider: Record<string, number>;
  appliedPaymentsByProvider: Record<string, number>;
  grossByCurrency: Array<{ currency: string; grossCents: number; payments: number }>;
}

export interface AnalyticsOverview {
  users: {
    total: number;
    premium: number;
    free: number;
    banned: number;
    newLast30Days: number;
    dau: number;
    mau: number;
  };
  subscriptions: { active: number };
  ai: { jobs: number; tokensIn: number; tokensOut: number; totalTokens: number };
  engagement: { pomodoroSessions: number; focusMinutes: number; tasksCompleted: number };
}

export interface SignupSeries {
  from: string;
  to: string;
  series: Array<{ date: string; count: number }>;
}

export interface Session {
  id: string;
  deviceId: string;
  userAgent: string | null;
  ip: string | null;
  createdAt: string;
  expiresAt: string;
}

export interface SubjectItem {
  id: string;
  userId: string;
  name: string;
  color: string | null;
  progressPercent: number;
  isArchived: boolean;
  createdAt: string;
}

export interface PlannedItem {
  id: string;
  userId: string;
  kind: string;
  title: string;
  plannedAt: string;
  completed: boolean;
  createdAt: string;
}

export interface AiJob {
  id: string;
  userId: string;
  status: string;
  failureReason: string | null;
  tokensIn: number | null;
  tokensOut: number | null;
  createdAt: string;
}

export interface BroadcastRecord {
  title: string;
  body: string | null;
  type: string;
  recipients: number;
  sentAt: string;
}

export interface AiSettings {
  enabled: boolean;
  apiKeySet: boolean;
  apiKeyPreview: string | null;
  apiKeySource: 'database' | 'env' | 'none';
  baseUrl: string;
  model: string;
  temperature: number;
  systemPrompt: string | null;
  promptOverrides: Partial<Record<AiJobType, string>>;
  audioMaxMb: number;
  updatedAt: string | null;
}

export type AiJobType = 'study_pack' | 'exam_questions' | 'quiz' | 'explain' | 'solve';

export interface UpdateAiSettingsPayload {
  enabled?: boolean;
  apiKey?: string;
  baseUrl?: string;
  model?: string;
  temperature?: number;
  systemPrompt?: string;
  promptOverrides?: Partial<Record<AiJobType, string>>;
  audioMaxMb?: number;
}

export interface Pricing {
  monthlyCents: number;
  yearlyCents: number;
  currency: string;
  source: { monthly: 'database' | 'env'; yearly: 'database' | 'env'; currency: 'database' | 'env' };
}

export interface PlatformSettings {
  premiumGatingEnabled: boolean;
  freeSubjectLimit: number;
  aiHourlyLimit: number;
  aiMonthlyLimit: number;
  maintenanceMode: boolean;
  maintenanceMessage: string | null;
  aiFeatureCosts: AiFeatureCosts;
  welcomeCoins: number;
  pointsPerSession: number;
  pointsPerChapter: number;
  pricing: Pricing;
  updatedAt: string | null;
}

export interface UpdatePlatformSettingsPayload {
  premiumGatingEnabled?: boolean;
  freeSubjectLimit?: number;
  aiHourlyLimit?: number;
  aiMonthlyLimit?: number;
  maintenanceMode?: boolean;
  maintenanceMessage?: string | null;
  premiumMonthlyPriceCents?: number | null;
  premiumYearlyPriceCents?: number | null;
  currency?: string | null;
  aiFeatureCosts?: Partial<AiFeatureCosts>;
  welcomeCoins?: number;
  pointsPerSession?: number;
  pointsPerChapter?: number;
}

export interface AiTestResult {
  ok: boolean;
  model?: string;
  error?: string;
}

/* ----------------------------- Coins ----------------------------- */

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

export interface CoinPackage {
  id: string;
  nameAr: string;
  nameEn: string;
  coins: number;
  priceCents: number;
  badge: string | null;
  sortOrder: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
}

export type CoinPackageInput = Omit<CoinPackage, 'id' | 'createdAt' | 'updatedAt'>;

export type CoinTransactionType =
  | 'purchase'
  | 'welcome'
  | 'grant'
  | 'spend'
  | 'refund'
  | 'admin_adjust';

export interface CoinTransaction {
  id: string;
  type: CoinTransactionType;
  amount: number;
  balanceAfter: number | null;
  feature: string | null;
  refId: string | null;
  note: string | null;
  createdAt: string;
}

export interface CoinWallet {
  balance: number;
  items: CoinTransaction[];
  nextCursor: string | null;
}
