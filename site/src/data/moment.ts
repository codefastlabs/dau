// Which sentence the hero types: a festival when the date in Vietnam is inside a seasonal
// window, otherwise the part of the day on the reader's own clock (docs/internal/Website.md,
// section 2). The head script (momentScript) repeats this choice before first paint; the test
// in tests/moment.test.ts runs it against momentAt.

import seasonsFile from "#data/seasons.json" with { type: "json" };
import {
  dayInVietnam,
  seasonIn,
  seasonWindows,
  type Season,
  type SeasonTable,
  type SeasonWindow,
} from "#data/season";

/** Ids of the hero sentences; each has the typing example `hero-<id>` for the whole sentence. */
export const moments = [
  "morning",
  "noon",
  "afternoon",
  "evening",
  "late",
  "christmas",
  "new-year",
  "tet",
  "default",
] as const;

export type Moment = (typeof moments)[number];

const festivalMoment: Record<Season, Moment> = {
  christmas: "christmas",
  newYear: "new-year",
  tet: "tet",
};

/** The part of the day for an hour of the reader's clock (0-23). */
export function timeOfDay(hour: number): Moment {
  if (hour < 5) return "late";
  if (hour < 11) return "morning";
  if (hour < 13) return "noon";
  if (hour < 18) return "afternoon";
  if (hour < 22) return "evening";
  return "late";
}

/**
 * The sentence for the instant `now`. The festival comes from the calendar day in Vietnam and
 * wins; otherwise `localHour`, by default the hour of the reader's own clock, decides.
 */
export function momentAt(
  now: Date,
  localHour = now.getHours(),
  table: SeasonTable = seasonsFile,
): Moment {
  const season = seasonIn(dayInVietnam(now), seasonWindows(table));
  return season ? festivalMoment[season] : timeOfDay(localHour);
}

/**
 * Inline script for the document head: sets `data-moment` on <html> before first paint, so
 * styles.css shows one hero sentence with no flash and no layout shift. It carries the seasonal
 * windows of seasons.json as data and the same rules as momentAt; without a script, or when it
 * throws, no attribute is set and the "default" sentence stays.
 */
export function momentScript(table: SeasonTable = seasonsFile): string {
  const windows = JSON.stringify(
    seasonWindows(table).map(({ season, from, to }: SeasonWindow) => [
      festivalMoment[season],
      from,
      to,
    ]),
  );
  return (
    "(function(){try{var n=new Date(),h=n.getHours(),i=0,w,p,m," +
    "d=new Intl.DateTimeFormat('en-CA',{timeZone:'Asia/Ho_Chi_Minh'}).format(n)," +
    `W=${windows};` +
    "for(;i<W.length&&!m;i++){w=W[i];p=w[1].length<6?d.slice(5):d;" +
    "if(w[1]<=w[2]?p>=w[1]&&p<=w[2]:p>=w[1]||p<=w[2])m=w[0]}" +
    "if(!m)m=h<5?'late':h<11?'morning':h<13?'noon':h<18?'afternoon':h<22?'evening':'late';" +
    "document.documentElement.setAttribute('data-moment',m)}catch(e){}})()"
  );
}
