import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { AdminAuditInterceptor } from '../../common/interceptors/admin-audit.interceptor';
import { AiModule } from '../ai/ai.module';
import { AiJob, AiJobSchema } from '../ai/schemas/ai-job.schema';
import { AnalyticsDaily, AnalyticsDailySchema } from '../analytics/schemas/analytics-daily.schema';
import { AuthModule } from '../auth/auth.module';
import { AuditLog, AuditLogSchema } from '../auth/schemas/audit-log.schema';
import { AuthSession, AuthSessionSchema } from '../auth/schemas/auth-session.schema';
import { CoinsModule } from '../coins/coins.module';
import { Notification, NotificationSchema } from '../notifications/schemas/notification.schema';
import { PlannedItem, PlannedItemSchema } from '../planned-items/schemas/planned-item.schema';
import { PlatformSettingsModule } from '../platform-settings/platform-settings.module';
import {
  PomodoroSession,
  PomodoroSessionSchema,
} from '../pomodoro/schemas/pomodoro-session.schema';
import { Streak, StreakSchema } from '../streaks/schemas/streak.schema';
import { Subject, SubjectSchema } from '../subjects/schemas/subject.schema';
import { PaymentEvent, PaymentEventSchema } from '../subscription/schemas/payment-event.schema';
import { Subscription, SubscriptionSchema } from '../subscription/schemas/subscription.schema';
import { User, UserSchema } from '../users/schemas/user.schema';
import { UsersModule } from '../users/users.module';

import { AdminAiController } from './admin-ai.controller';
import { AdminAnalyticsController } from './admin-analytics.controller';
import { AdminAnalyticsService } from './admin-analytics.service';
import { AdminAuditController } from './admin-audit.controller';
import { AdminAuditService } from './admin-audit.service';
import { AdminCoinsController } from './admin-coins.controller';
import { AdminContentController } from './admin-content.controller';
import { AdminContentService } from './admin-content.service';
import { AdminNotificationsController } from './admin-notifications.controller';
import { AdminNotificationsService } from './admin-notifications.service';
import { AdminPaymentsController } from './admin-payments.controller';
import { AdminPaymentsService } from './admin-payments.service';
import { AdminPlatformController } from './admin-platform.controller';
import { AdminSubscriptionsController } from './admin-subscriptions.controller';
import { AdminSubscriptionsService } from './admin-subscriptions.service';
import { AdminUsersController } from './admin-users.controller';
import { AdminUsersService } from './admin-users.service';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: User.name, schema: UserSchema },
      { name: Subscription.name, schema: SubscriptionSchema },
      { name: PaymentEvent.name, schema: PaymentEventSchema },
      { name: Streak.name, schema: StreakSchema },
      { name: AnalyticsDaily.name, schema: AnalyticsDailySchema },
      { name: AiJob.name, schema: AiJobSchema },
      { name: PomodoroSession.name, schema: PomodoroSessionSchema },
      { name: PlannedItem.name, schema: PlannedItemSchema },
      { name: Subject.name, schema: SubjectSchema },
      { name: Notification.name, schema: NotificationSchema },
      { name: AuthSession.name, schema: AuthSessionSchema },
      { name: AuditLog.name, schema: AuditLogSchema },
    ]),
    AuthModule,
    UsersModule,
    AiModule,
    PlatformSettingsModule,
    CoinsModule,
  ],
  controllers: [
    AdminCoinsController,
    AdminUsersController,
    AdminSubscriptionsController,
    AdminAnalyticsController,
    AdminNotificationsController,
    AdminContentController,
    AdminAiController,
    AdminPlatformController,
    AdminPaymentsController,
    AdminAuditController,
  ],
  providers: [
    AdminUsersService,
    AdminSubscriptionsService,
    AdminAnalyticsService,
    AdminNotificationsService,
    AdminContentService,
    AdminPaymentsService,
    AdminAuditService,
    AdminAuditInterceptor,
  ],
})
export class AdminModule {}
