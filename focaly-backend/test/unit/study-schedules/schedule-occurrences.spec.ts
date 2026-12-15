import {
  nextOccurrenceStart,
  occurrenceStart,
  occursOnDay,
} from '../../../src/modules/study-schedules/schedule-occurrences';

describe('schedule occurrences', () => {
  // Monday 2026-06-01 18:00 in Cairo (UTC+3 in summer).
  const weekly = { startAt: new Date('2026-06-01T15:00:00Z'), daysOfWeek: [1, 3] };

  it('repeats on the chosen weekdays from the first day on', () => {
    expect(occursOnDay(weekly, '2026-05-25', 'Africa/Cairo')).toBe(false); // before start
    expect(occursOnDay(weekly, '2026-06-01', 'Africa/Cairo')).toBe(true); // Mon
    expect(occursOnDay(weekly, '2026-06-02', 'Africa/Cairo')).toBe(false); // Tue
    expect(occursOnDay(weekly, '2026-06-03', 'Africa/Cairo')).toBe(true); // Wed
    expect(occursOnDay(weekly, '2026-09-14', 'Africa/Cairo')).toBe(true); // months later
  });

  it('treats an empty weekday list as a one-off session', () => {
    const once = { startAt: weekly.startAt, daysOfWeek: [] };
    expect(occursOnDay(once, '2026-06-01', 'Africa/Cairo')).toBe(true);
    expect(occursOnDay(once, '2026-06-08', 'Africa/Cairo')).toBe(false);
  });

  it('uses the local day, not the UTC day', () => {
    // 23:30 Sunday in Cairo is still Sunday there although it is 20:30 UTC.
    const late = { startAt: new Date('2026-06-07T20:30:00Z'), daysOfWeek: [0] };
    expect(occursOnDay(late, '2026-06-07', 'Africa/Cairo')).toBe(true);
    expect(occurrenceStart(late, '2026-06-14', 'Africa/Cairo').toISOString()).toBe(
      '2026-06-14T20:30:00.000Z',
    );
  });

  it('keeps the wall-clock time across a DST change', () => {
    // 18:00 New York on a Monday in winter (UTC-5).
    const ny = { startAt: new Date('2026-03-02T23:00:00Z'), daysOfWeek: [1] };
    // After the switch to summer time (2026-03-08) 18:00 is 22:00 UTC.
    expect(occurrenceStart(ny, '2026-03-09', 'America/New_York').toISOString()).toBe(
      '2026-03-09T22:00:00.000Z',
    );
  });

  it('finds the next session strictly after a moment', () => {
    const after = new Date('2026-06-01T15:00:00Z'); // exactly Monday's start
    expect(nextOccurrenceStart(weekly, after, 'Africa/Cairo')?.toISOString()).toBe(
      '2026-06-03T15:00:00.000Z',
    );
    const beforeStart = new Date('2026-05-20T00:00:00Z');
    expect(nextOccurrenceStart(weekly, beforeStart, 'Africa/Cairo')?.toISOString()).toBe(
      '2026-06-01T15:00:00.000Z',
    );
  });

  it('has no next session for a past one-off', () => {
    const once = { startAt: weekly.startAt, daysOfWeek: [] };
    expect(nextOccurrenceStart(once, new Date('2026-06-02T00:00:00Z'), 'Africa/Cairo')).toBeNull();
  });
});

describe('schedule occurrences far ahead', () => {
  it('finds the first session of a schedule that starts weeks from now', () => {
    const later = { startAt: new Date('2026-09-07T15:00:00Z'), daysOfWeek: [1] };
    expect(
      nextOccurrenceStart(later, new Date('2026-06-01T00:00:00Z'), 'Africa/Cairo')?.toISOString(),
    ).toBe('2026-09-07T15:00:00.000Z');
  });
});
