import { EventBus } from '@nestjs/cqrs';
import { Model } from 'mongoose';

import { AuditLogDocument } from '../../../src/modules/auth/schemas/audit-log.schema';
import { PaymentEventsRepository } from '../../../src/modules/subscription/payment-events.repository';
import { PaymentEventDocument } from '../../../src/modules/subscription/schemas/payment-event.schema';
import { SubscriptionsRepository } from '../../../src/modules/subscription/subscriptions.repository';
import { SubscriptionsService } from '../../../src/modules/subscription/subscriptions.service';
import { UsersRepository } from '../../../src/modules/users/users.repository';

/**
 * Providers retry webhooks, and reconciliation can re-see a payment the webhook
 * already applied. The second sighting must not rewrite the first one's
 * outcome: the admin dashboard counts revenue from `outcome: 'applied'`, so
 * downgrading a settled payment to `noop` erases real money from the reports.
 */
describe('Duplicate payment events', () => {
  let service: SubscriptionsService;
  let payEventsRepo: jest.Mocked<PaymentEventsRepository>;

  const event = { _id: 'pe-1' } as unknown as PaymentEventDocument;

  beforeEach(() => {
    payEventsRepo = {
      insertIdempotent: jest.fn(),
      markProcessed: jest.fn(),
      markDuplicate: jest.fn(),
    } as unknown as jest.Mocked<PaymentEventsRepository>;

    service = new SubscriptionsService(
      { findByProvider: jest.fn(), upsert: jest.fn() } as unknown as SubscriptionsRepository,
      payEventsRepo,
      { updateById: jest.fn() } as unknown as UsersRepository,
      { publish: jest.fn() } as unknown as EventBus,
      { create: jest.fn() } as unknown as Model<AuditLogDocument>,
    );
  });

  const replay = () =>
    service.applyEvent({
      provider: 'paymob',
      eventId: 'paymob-tx-514418745',
      providerSubId: '514418745',
      userId: '507f1f77bcf86cd799439011',
      status: 'active',
      currentPeriodEnd: new Date('2026-09-13T00:00:00Z'),
      eventTimestamp: new Date('2026-08-13T01:08:54Z'),
      rawPayload: {},
      amountCents: 9_900,
      currency: 'EGP',
      plan: 'monthly',
    });

  it('never overwrites the outcome of an already-recorded payment', async () => {
    payEventsRepo.insertIdempotent.mockResolvedValue({ event, isNew: false });

    const result = await replay();

    expect(result).toEqual({ outcome: 'noop' });
    expect(payEventsRepo.markDuplicate).toHaveBeenCalledWith('pe-1');
    // markProcessed is what used to flip `applied` to `noop`.
    expect(payEventsRepo.markProcessed).not.toHaveBeenCalled();
  });

  it('still stamps an outcome on a genuinely new event', async () => {
    payEventsRepo.insertIdempotent.mockResolvedValue({ event, isNew: true });

    const result = await replay();

    expect(result).toEqual({ outcome: 'applied' });
    expect(payEventsRepo.markProcessed).toHaveBeenCalledWith('pe-1', 'applied');
  });
});
