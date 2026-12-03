import { Module } from '@nestjs/common';
import { CqrsModule } from '@nestjs/cqrs';
import { MongooseModule } from '@nestjs/mongoose';

import { AuditLog, AuditLogSchema } from '../auth/schemas/audit-log.schema';
import { CoinsModule } from '../coins/coins.module';
import { PlatformSettingsModule } from '../platform-settings/platform-settings.module';
import { UsersModule } from '../users/users.module';

import { AppleIapService } from './apple-iap.service';
import { GoogleIapService } from './google-iap.service';
import { PaymentEventsRepository } from './payment-events.repository';
import { PaymobCheckoutAttemptsRepository } from './paymob-checkout-attempts.repository';
import { PaymobFulfillmentService } from './paymob-fulfillment.service';
import { PaymobReconciliationService } from './paymob-reconciliation.service';
import { PaymobController } from './paymob.controller';
import { PaymobService } from './paymob.service';
import { PaymentEvent, PaymentEventSchema } from './schemas/payment-event.schema';
import {
  PaymobCheckoutAttempt,
  PaymobCheckoutAttemptSchema,
} from './schemas/paymob-checkout-attempt.schema';
import { Subscription, SubscriptionSchema } from './schemas/subscription.schema';
import { SubscriptionMaintenanceService } from './subscription-maintenance.service';
import { SubscriptionController } from './subscription.controller';
import { SubscriptionsRepository } from './subscriptions.repository';
import { SubscriptionsService } from './subscriptions.service';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: Subscription.name, schema: SubscriptionSchema },
      { name: PaymentEvent.name, schema: PaymentEventSchema },
      { name: PaymobCheckoutAttempt.name, schema: PaymobCheckoutAttemptSchema },
      { name: AuditLog.name, schema: AuditLogSchema },
    ]),
    CqrsModule,
    UsersModule,
    PlatformSettingsModule,
    CoinsModule,
  ],
  controllers: [SubscriptionController, PaymobController],
  providers: [
    SubscriptionsService,
    SubscriptionsRepository,
    PaymentEventsRepository,
    PaymobCheckoutAttemptsRepository,
    GoogleIapService,
    AppleIapService,
    PaymobService,
    PaymobFulfillmentService,
    PaymobReconciliationService,
    SubscriptionMaintenanceService,
  ],
  exports: [SubscriptionsService, SubscriptionsRepository],
})
export class SubscriptionModule {}
