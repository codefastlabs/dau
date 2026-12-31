// Finding an app by what a reader types (sections/AppSearch.tsx). Pure functions, so tests can feed
// them entries.

/** What is known about an app: a typing test's result, or that nobody has typed in it yet. */
export type SearchResult = "right" | "underline" | "underlineInBrowser" | "untested";

export interface SearchableApp {
  name: string;
  result: SearchResult;
  /** Other names readers know it by: its name in the other language, its maker's name for it. */
  aliases: readonly string[];
}

/** Lower case without marks, so "loi nhac" finds "Lời nhắc". */
export const folded = (text: string): string =>
  text.normalize("NFD").replace(/\p{M}/gu, "").replace(/[đĐ]/g, "d").toLowerCase().trim();

const mostHits = 4;

/**
 * The apps whose name, or one of whose other names, holds `query`; first those whose name starts
 * with it, then in the order given.
 */
export function findApps(apps: readonly SearchableApp[], query: string): SearchableApp[] {
  const wanted = folded(query);
  if (wanted === "") return [];
  const names = (app: SearchableApp) => [app.name, ...app.aliases].map(folded);
  const hits = apps.filter((app) => names(app).some((name) => name.includes(wanted)));
  const starts = (app: SearchableApp) => names(app).some((name) => name.startsWith(wanted));
  return [...hits.filter(starts), ...hits.filter((app) => !starts(app))].slice(0, mostHits);
}
