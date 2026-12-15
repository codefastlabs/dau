// How the measured apps of CompatibilityList.json are counted and grouped for the page
// (docs/internal/Website.md, sections 3 and 7). Pure functions, so tests can feed them entries.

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

/** The kinds of app the verified list is grouped by, in the order the page shows them. */
export const appCategories = [
  "browsers",
  "codeEditors",
  "aiAssistants",
  "documents",
  "messaging",
] as const;

export type AppCategory = (typeof appCategories)[number];

export const nameIn = (name: LocalizedName, locale: Locale): string =>
  typeof name === "string" ? name : name[locale];

/** The name `locale`'s readers know the app by. */
export const displayName = (entry: CompatibilityEntry, locale: Locale): string =>
  entry.localizedNames?.[locale] ?? nameIn(entry.name, locale);

/** The English name: the stable key of the category map and of the reasons in the dictionaries. */
export const englishName = (entry: CompatibilityEntry): string => nameIn(entry.name, "en");

/** Measured typing correctly in place and not labelled "Đề xuất" (docs/internal/Website.md, section 3). */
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

export interface AppGroup {
  category: AppCategory;
  apps: string[];
}

/**
 * The verified apps by category, names in `locale`'s alphabetical order, empty categories left
 * out. The category of an app is an editorial choice kept in app-categories.json; an app without
 * one throws, so a newly verified app cannot drop off the page unnoticed.
 */
export function groupByCategory(
  verified: readonly CompatibilityEntry[],
  categoryOf: Readonly<Record<string, string>>,
  locale: Locale,
): AppGroup[] {
  const names = verified.map(englishName);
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
      apps: verified
        .filter((entry) => categoryOf[englishName(entry)] === category)
        .map((entry) => displayName(entry, locale))
        .sort((a, b) => a.localeCompare(b, locale)),
    }))
    .filter((group) => group.apps.length > 0);
}
