import { CoinsService } from '../../../src/modules/coins/coins.service';
import { PaymentEventsRepository } from '../../../src/modules/subscription/payment-events.repository';
import { PaymobCheckoutAttemptsRepository } from '../../../src/modules/subscription/paymob-checkout-attempts.repository';
import { PaymobFulfillmentService } from '../../../src/modules/subscription/paymob-fulfillment.service';
import { PaymobReconciliationService } from '../../../src/modules/subscription/paymob-reconciliation.service';
import { PaymobService } from '../../../src/modules/subscription/paymob.service';
import { PaymobCheckoutAttemptDocument } from '../../../src/modules/subscription/schemas/paymob-checkout-attempt.schema';
import { SubscriptionsService } from '../../../src/modules/subscription/subscriptions.service';

const MONTHLY_CENTS = 9_900;
const YEARLY_CENTS = 99_900;
const USER_ID = '507f1f77bcf86cd799439011';
const PAID_AT = '2026-08-13T01:08:54.128398';

function attempt(overrides: Partial<PaymobCheckoutAttemptDocument> = {}) {
  return {
    _id: 'attempt-1',
    userId: USER_ID,
    specialReference: `zakerly-user-${USER_ID}-abc`,
    plan: 'monthly',
    packageId: null,
    coins: null,
    amountCents: MONTHLY_CENTS,
    currency: 'EGP',
    status: 'pending',
    createdAt: new Date('2026-08-13T01:00:00Z'),
    ...overrides,
  } as unknown as PaymobCheckoutAttemptDocument;
}

function paidTransaction(amountCents = MONTHLY_CENTS, currency = 'EGP') {
  return { id: 514418745, success: true, amount_cents: amountCents, currency, created_at: PAID_AT };
}

/** The single argument applyEvent was called with, typed for the assertion. */
function appliedInput<T>(mock: jest.Mock): T {
  const call = mock.mock.calls[0] as [T] | undefined;
  return call![0];
}

describe('PaymobReconciliationService', () => {
  let inquireOrderByReference: jest.Mock;
  let applyEvent: jest.Mock;
  let settle: jest.Mock;
  let markChecked: jest.Mock;
  let credit: jest.Mock;
  let pendingAttempts: PaymobCheckoutAttemptDocument[];
  let service: PaymobReconciliationService;

  beforeEach(() => {
    inquireOrderByReference = jest.fn();
    applyEvent = jest.fn(() => Promise.resolve({ outcome: 'applied' }));
    settle = jest.fn(() => Promise.resolve(null));
    markChecked = jest.fn(() => Promise.resolve(null));
    credit = jest.fn(() => Promise.resolve({ applied: true, balance: 100, transactionId: 'ct-1' }));
    pendingAttempts = [attempt()];

    const paymobService = {
      inquireOrderByReference,
      getCurrency: () => Promise.resolve('EGP'),
      resolvePlanFromAmount: (amount: unknown) => {
        const paid = Number(amount);
        if (paid >= YEARLY_CENTS) return Promise.resolve('yearly');
        if (paid >= MONTHLY_CENTS) return Promise.resolve('monthly');
        return Promise.resolve(null);
      },
    } as unknown as PaymobService;

    const attemptsRepo = {
      settle,
      markChecked,
      findPendingForUser: () => Promise.resolve(pendingAttempts),
    } as unknown as PaymobCheckoutAttemptsRepository;

    const fulfillment = new PaymobFulfillmentService(
      paymobService,
      attemptsRepo,
      {
        insertIdempotent: jest.fn(() => Promise.resolve({ event: { _id: 'pe-1' }, isNew: true })),
        markProcessed: jest.fn(),
        markDuplicate: jest.fn(),
      } as unknown as PaymentEventsRepository,
      { credit } as unknown as CoinsService,
      { applyEvent } as unknown as SubscriptionsService,
    );

    service = new PaymobReconciliationService(paymobService, attemptsRepo, fulfillment);
  });

  it('recovers a payment the webhook never delivered', async () => {
    inquireOrderByReference.mockResolvedValue(paidTransaction());

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ checked: 1, recovered: 1, transactionIds: ['514418745'] });
    expect(applyEvent).toHaveBeenCalledTimes(1);
    expect(settle).toHaveBeenCalledWith('attempt-1', 'paid', '514418745');
  });

  it('reuses the webhook event id so a payment cannot be granted twice', async () => {
    inquireOrderByReference.mockResolvedValue(paidTransaction());

    await service.reconcileUser(USER_ID);

    const applied = appliedInput<{ eventId: string; providerSubId: string }>(applyEvent);
    expect(applied.eventId).toBe('paymob-tx-514418745');
    expect(applied.providerSubId).toBe('514418745');
  });

  it('counts an already-applied payment as found, not recovered', async () => {
    inquireOrderByReference.mockResolvedValue(paidTransaction());
    applyEvent.mockResolvedValue({ outcome: 'noop' });

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ checked: 1, recovered: 0 });
    // The attempt is still settled — it was paid, we just knew already.
    expect(settle).toHaveBeenCalledWith('attempt-1', 'paid', '514418745');
  });

  it('dates the subscription period from the payment, not from the recovery', async () => {
    inquireOrderByReference.mockResolvedValue(paidTransaction());

    await service.reconcileUser(USER_ID);

    const applied = appliedInput<{ currentPeriodEnd: Date }>(applyEvent);
    const expected = new Date(PAID_AT);
    expected.setMonth(expected.getMonth() + 1);
    expect(applied.currentPeriodEnd.toISOString()).toBe(expected.toISOString());
  });

  it('grants nothing when Paymob reports no successful transaction', async () => {
    inquireOrderByReference.mockResolvedValue(null);

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ checked: 1, recovered: 0 });
    expect(applyEvent).not.toHaveBeenCalled();
    expect(markChecked).toHaveBeenCalledWith('attempt-1', 'no_successful_transaction');
  });

  it('grants the plan the amount covers, not the plan the checkout asked for', async () => {
    // Attempt was started as monthly; Paymob confirms a yearly-sized payment.
    inquireOrderByReference.mockResolvedValue(paidTransaction(YEARLY_CENTS));

    await service.reconcileUser(USER_ID);

    const applied = appliedInput<{ plan: string }>(applyEvent);
    expect(applied.plan).toBe('yearly');
  });

  it('refuses an amount that matches no plan price', async () => {
    inquireOrderByReference.mockResolvedValue(paidTransaction(1));

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ recovered: 0 });
    expect(applyEvent).not.toHaveBeenCalled();
    expect(markChecked).toHaveBeenCalledWith('attempt-1', 'amount_mismatch');
  });

  it('refuses a payment made in another currency', async () => {
    inquireOrderByReference.mockResolvedValue(paidTransaction(MONTHLY_CENTS, 'USD'));

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ recovered: 0 });
    expect(applyEvent).not.toHaveBeenCalled();
    expect(markChecked).toHaveBeenCalledWith('attempt-1', 'currency_mismatch');
  });

  it('keeps going when one inquiry throws', async () => {
    inquireOrderByReference.mockRejectedValue(new Error('paymob unreachable'));

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ checked: 1, recovered: 0 });
    expect(markChecked).toHaveBeenCalledWith('attempt-1', 'inquiry_failed');
  });

  it('recovers a missed coin purchase and credits the coins on record', async () => {
    pendingAttempts = [attempt({ plan: null, packageId: 'pkg-1', coins: 250, amountCents: 7_500 })];
    inquireOrderByReference.mockResolvedValue(paidTransaction(7_500));

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ checked: 1, recovered: 1, transactionIds: ['514418745'] });
    expect(credit).toHaveBeenCalledWith(
      expect.objectContaining({
        amount: 250,
        idempotencyKey: 'purchase:paymob:514418745',
      }),
    );
    expect(applyEvent).not.toHaveBeenCalled();
    expect(settle).toHaveBeenCalledWith('attempt-1', 'paid', '514418745');
  });

  it('counts a coin purchase the webhook already credited as found, not recovered', async () => {
    pendingAttempts = [attempt({ plan: null, packageId: 'pkg-1', coins: 250, amountCents: 7_500 })];
    inquireOrderByReference.mockResolvedValue(paidTransaction(7_500));
    credit.mockResolvedValue({ applied: false, balance: 250, transactionId: null });

    const result = await service.reconcileUser(USER_ID);

    expect(result).toMatchObject({ checked: 1, recovered: 0 });
    expect(settle).toHaveBeenCalledWith('attempt-1', 'paid', '514418745');
  });
});
