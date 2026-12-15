import { Logger } from '@nestjs/common';
import { EventsHandler, IEventHandler } from '@nestjs/cqrs';

import { ScheduleChangedEvent } from '../../../shared/events/schedule-changed.event';
import { ScheduleReminderService } from '../schedule-reminder.service';

@EventsHandler(ScheduleChangedEvent)
export class ScheduleChangedHandler implements IEventHandler<ScheduleChangedEvent> {
  private readonly logger = new Logger(ScheduleChangedHandler.name);

  constructor(private readonly reminders: ScheduleReminderService) {}

  async handle(event: ScheduleChangedEvent): Promise<void> {
    if (event.kind === 'deleted') {
      await this.reminders.cancel(event.scheduleId);
      this.logger.log(`Cancelled notification jobs for deleted schedule ${event.scheduleId}`);
      return;
    }

    await this.reminders.sync(event.scheduleId);
    this.logger.log(`Synced notification jobs for schedule ${event.scheduleId} (${event.kind})`);
  }
}
