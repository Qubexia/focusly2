import { Controller, Get, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';

import { CurrentUser, CurrentUserPayload } from '../../common/decorators/current-user.decorator';
import { dayjs } from '../../common/utils/day.util';

import { AnalyticsService } from './analytics.service';

@ApiTags('Analytics')
@Controller({ path: 'analytics', version: '1' })
export class AnalyticsController {
  constructor(private readonly analyticsService: AnalyticsService) {}

  @Get('summary')
  async getSummary(
    @CurrentUser() user: CurrentUserPayload,
    @Query('from') from?: string,
    @Query('to') to?: string,
  ) {
    const { fromDate, toDate } = this.resolveRange(from, to);
    return this.analyticsService.summary(user.id, fromDate, toDate);
  }

  @Get('by-subject')
  async getBySubject(
    @CurrentUser() user: CurrentUserPayload,
    @Query('from') from?: string,
    @Query('to') to?: string,
  ) {
    const { fromDate, toDate } = this.resolveRange(from, to);
    return this.analyticsService.bySubject(user.id, fromDate, toDate);
  }

  @Get('heatmap')
  async getHeatmap(@CurrentUser() user: CurrentUserPayload, @Query('year') year: string) {
    return this.analyticsService.heatmap(user.id, Number(year));
  }

  @Get('performance')
  async getPerformance(
    @CurrentUser() user: CurrentUserPayload,
    @Query('from') from?: string,
    @Query('to') to?: string,
  ) {
    const { fromDate, toDate } = this.resolveRange(from, to);
    return this.analyticsService.performance(user.id, fromDate, toDate);
  }

  private resolveRange(from?: string, to?: string): { fromDate: Date; toDate: Date } {
    const now = dayjs();
    const parsedFrom = from ? dayjs(from) : null;
    const parsedTo = to ? dayjs(to) : null;

    const toDate =
      parsedTo?.isValid() == true ? parsedTo.endOf('day').toDate() : now.endOf('day').toDate();
    const fromDate =
      parsedFrom?.isValid() == true
        ? parsedFrom.startOf('day').toDate()
        : dayjs(toDate).subtract(6, 'day').startOf('day').toDate();

    return { fromDate, toDate };
  }
}
