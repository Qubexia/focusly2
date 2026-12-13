import { dayjs, resolveTimezone } from '../../common/utils/day.util';

/**
 * A study schedule repeats weekly on `daysOfWeek` (0=Sun..6=Sat) at the time
 * of day of `startAt`, from the day of `startAt` onwards. `endAt` is the end
 * of a session (its duration), not the end of the repetition.
 */
export interface OccurrenceSource {
  startAt: Date;
  daysOfWeek: number[];
}

function startDayKey(source: OccurrenceSource, zone: string): string {
  return dayjs(source.startAt).tz(zone).format('YYYY-MM-DD');
}

/** Whether the schedule has a session on the local day `dayKey` (YYYY-MM-DD). */
export function occursOnDay(source: OccurrenceSource, dayKey: string, tz: string): boolean {
  const zone = resolveTimezone(tz);
  const first = startDayKey(source, zone);
  if (dayKey < first) return false;
  if (source.daysOfWeek.length === 0) return dayKey === first;
  const weekday = dayjs.tz(dayKey, zone).day();
  return source.daysOfWeek.includes(weekday);
}

/** Start instant of the session on local day `dayKey`. */
export function occurrenceStart(source: OccurrenceSource, dayKey: string, tz: string): Date {
  const zone = resolveTimezone(tz);
  // Parse the wall-clock time in the zone (not setters on a zoned value) so
  // the result stays right on DST change days.
  const time = dayjs(source.startAt).tz(zone).format('HH:mm');
  return dayjs.tz(`${dayKey} ${time}`, zone).toDate();
}

/**
 * Start of the first session that begins strictly after `after`, looking at
 * most `horizonDays` past the later of `after` and the first session (a
 * weekly repeat always has one within 8 days).
 */
export function nextOccurrenceStart(
  source: OccurrenceSource,
  after: Date,
  tz: string,
  horizonDays = 8,
): Date | null {
  const zone = resolveTimezone(tz);
  // Nothing happens before the first session, which may be weeks ahead.
  const from = after.getTime() > source.startAt.getTime() ? after : source.startAt;
  let cursor = dayjs(from).tz(zone).startOf('day');
  for (let i = 0; i <= horizonDays; i += 1, cursor = cursor.add(1, 'day')) {
    const key = cursor.format('YYYY-MM-DD');
    if (!occursOnDay(source, key, zone)) continue;
    const start = occurrenceStart(source, key, zone);
    if (start.getTime() > after.getTime()) return start;
  }
  return null;
}
