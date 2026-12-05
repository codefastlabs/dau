// Which seasonal theme the support card wears on a given day (D39; docs/internal/Website.md, section 10).
// The windows and the days of mùng 1 Tết are data (seasons.json); the code computes no lunar dates.

import seasonsFile from "#data/seasons.json" with { type: "json" };

export type Season = "christmas" | "newYear" | "tet";

/** Month-day window, `MM-DD`; a window whose end is before its start runs over New Year's Eve. */
interface YearWindow {
  from: string;
  to: string;
}

export interface SeasonTable {
  christmas: YearWindow;
  newYear: YearWindow;
  tet: {
    daysBeforeFirstDay: number;
    daysAfterFirstDay: number;
    /** `YYYY-MM-DD` of mùng 1 for each year, each checked against two sources. */
    firstDays: readonly string[];
  };
}

/** `YYYY-MM-DD` shifted by a number of days, in UTC so no time zone moves it. */
function shiftDay(day: string, days: number): string {
  const date = new Date(`${day}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() + days);
  return date.toISOString().slice(0, 10);
}

/** One stretch of days with a theme: `MM-DD` bounds repeat every year, `YYYY-MM-DD` bounds are one stretch. */
export interface SeasonWindow {
  season: Season;
  from: string;
  to: string;
}

/**
 * Every window of the table as plain bounds, the Tết windows expanded around each mùng 1. It is
 * the one form both the Contribute band (seasonOn) and the head script of the hero
 * (data/moment.ts) read.
 */
export function seasonWindows(table: SeasonTable = seasonsFile): SeasonWindow[] {
  const { daysBeforeFirstDay, daysAfterFirstDay, firstDays } = table.tet;
  return [
    { season: "christmas", ...table.christmas },
    { season: "newYear", ...table.newYear },
    ...firstDays.map((first) => ({
      season: "tet" as const,
      from: shiftDay(first, -daysBeforeFirstDay),
      to: shiftDay(first, daysAfterFirstDay),
    })),
  ];
}

/** The theme of a calendar day (`YYYY-MM-DD`) in `windows`, or nothing outside every window. */
export function seasonIn(day: string, windows: readonly SeasonWindow[]): Season | undefined {
  return windows.find(({ from, to }) => {
    const point = from.length === 5 ? day.slice(5) : day;
    return from <= to ? point >= from && point <= to : point >= from || point <= to;
  })?.season;
}

/** The theme for a calendar day (`YYYY-MM-DD`), or nothing outside every window. */
export function seasonOn(day: string, table: SeasonTable = seasonsFile): Season | undefined {
  return seasonIn(day, seasonWindows(table));
}

/** The calendar day in Vietnam (`YYYY-MM-DD`) at the moment `now`, wherever the reader is. */
export function dayInVietnam(now: Date): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Ho_Chi_Minh" }).format(now);
}
