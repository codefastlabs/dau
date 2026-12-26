// How the measured apps of CompatibilityList.json are counted and grouped for the page
// (docs/internal/Website.md, "Ứng dụng đã thử"). Pure functions, so tests can feed them entries.

import type { Locale } from "#i18n/locale";

export type LocalizedName = string | Record<Locale, string>;

export interface CompatibilityEntry {
  name: LocalizedName;
  /** The name where it differs from `name`, for an app macOS names in the language (the app reads `name` only). */
  localizedNames?: Partial<Record<Locale, string>>;
  suggestUnderline?: boolean;
  measured?: boolean;
  inPlaceCorrect?: boolean;
  measuredMacOS?: string;
}

/** The kinds of app the list is grouped by, in the order the page shows them. */
export const appCategories = [
  "browsers",
  "messaging",
  "documents",
  "codeEditors",
  "terminals",
  "design",
  "aiAssistants",
] as const;

export type AppCategory = (typeof appCategories)[number];

export const nameIn = (name: LocalizedName, locale: Locale): string =>
  typeof name === "string" ? name : name[locale];

/** The name `locale`'s readers know the app by. */
export const displayName = (entry: CompatibilityEntry, locale: Locale): string =>
  entry.localizedNames?.[locale] ?? nameIn(entry.name, locale);

/** The English name: the stable key of the category map and of the reasons in the dictionaries. */
export const englishName = (entry: CompatibilityEntry): string => nameIn(entry.name, "en");

/** Measured typing correctly in place and not labelled "Đề xuất". */
export const isVerified = (entry: CompatibilityEntry): boolean =>
  Boolean(entry.measured && entry.inPlaceCorrect && !entry.suggestUnderline);

export interface CompatibilitySplit {
  /** Every measured app: the three groups below add up to it. */
  measured: number;
  verified: CompatibilityEntry[];
  /** Labelled "Đề xuất": underlining measured right where typing in place measured wrong (D13). */
  suggested: CompatibilityEntry[];
  /** Measured, but not enough to call typing correct. */
  unverified: CompatibilityEntry[];
}

export function splitCompatibility(entries: readonly CompatibilityEntry[]): CompatibilitySplit {
  const measured = entries.filter((entry) => entry.measured);
  const verified = measured.filter(isVerified);
  const suggested = measured.filter((entry) => entry.suggestUnderline);
  const unverified = measured.filter((entry) => !isVerified(entry) && !entry.suggestUnderline);
  return { measured: measured.length, verified, suggested, unverified };
}

/** What the typing test found: right in place, right with underlining (D13), or still wrong. */
export type AppResult = "right" | "underline" | "wrong";

const results: AppResult[] = ["right", "underline", "wrong"];

const resultOf = (entry: CompatibilityEntry): AppResult =>
  isVerified(entry) ? "right" : entry.suggestUnderline ? "underline" : "wrong";

export interface AppGroup {
  category: AppCategory;
  apps: { name: string; result: AppResult }[];
}

/**
 * The measured apps by category, empty categories left out: the apps that type right first, then
 * the exceptions, each in `locale`'s alphabetical order. The category of an app is an editorial
 * choice kept in app-categories.json; an app without one throws, so a newly measured app cannot
 * drop off the page unnoticed.
 */
export function groupByCategory(
  entries: readonly CompatibilityEntry[],
  categoryOf: Readonly<Record<string, string>>,
  locale: Locale,
): AppGroup[] {
  const measured = entries.filter((entry) => entry.measured);
  const names = measured.map(englishName);
  const missing = names.filter((name) => !(name in categoryOf));
  if (missing.length > 0) {
    throw new Error(`app-categories.json has no category for: ${missing.join(", ")}`);
  }
  const unknown = names.filter((name) => !appCategories.includes(categoryOf[name] as AppCategory));
  if (unknown.length > 0) {
    throw new Error(`app-categories.json: unknown category for: ${unknown.join(", ")}`);
  }
  return appCategories
    .map((category) => ({
      category,
      apps: measured
        .filter((entry) => categoryOf[englishName(entry)] === category)
        .map((entry) => ({ name: displayName(entry, locale), result: resultOf(entry) }))
        .sort(
          (a, b) =>
            results.indexOf(a.result) - results.indexOf(b.result) ||
            a.name.localeCompare(b.name, locale),
        ),
    }))
    .filter((group) => group.apps.length > 0);
}
