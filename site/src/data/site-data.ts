// Every number and promise on the page, read at build time from files in the repository
// (docs/internal/research/WebsiteStack.md, "Dữ liệu lúc build"). A value without data stays undefined,
// and the page shows the bracketed slot instead (N5).

import compatibilityFile from "../../../Apps/Dau/Resources/CompatibilityList.json" with { type: "json" };
import supportersFile from "../../../Apps/Dau/Resources/Supporters.json" with { type: "json" };
import appcastXml from "#site/appcast.xml?raw";
import type { Locale } from "#i18n/locale";
import { releasesUrl } from "#links";
import type { VietQRAccount } from "#data/viet-qr";
import { parseAppcast, selectItem, type AppcastItem } from "#data/appcast";
import checksums from "#data/checksums.json" with { type: "json" };
import distribution from "#data/distribution.json" with { type: "json" };
import expensesFile from "#data/expenses.json" with { type: "json" };
import measurementsFile from "#data/measurements.json" with { type: "json" };
import appCategoriesFile from "#data/app-categories.json" with { type: "json" };
import {
  englishName,
  groupByCategory,
  displayName,
  splitCompatibility,
  type AppGroup,
  type CompatibilityEntry,
} from "#data/compatibility";

export interface HeavyLoad {
  /** The release tag the run measured ("v0.1.0-beta.5"); null for a run not meant for a release. */
  tag: string | null;
  /** Display names of the apps the run typed in. */
  apps: string[];
  /** p99 of every replacing key of the Dấu cells under load, as one sample (scripts/release/record-measurements.sh). */
  p99Ms: number;
  /** How many replacing keys that p99 is taken over. */
  p99Samples: number;
  p99Build: string;
  rssMB: number;
  rssBuild: string;
  machine: string;
  macOS: string;
  date: string;
  commit: string;
}

export interface EngineTests {
  cases: number;
  commit: string;
  date: string;
}

export interface Expense {
  date: string;
  item: Record<Locale, string>;
  amount: number;
  currency: string;
}

export interface Supporter {
  name: string;
  since: string;
}

/** The build the download section offers, or undefined while the feed has no item. */
export const offeredBuild: AppcastItem | undefined = selectItem(parseAppcast(appcastXml));

export const downloadUrl: string = offeredBuild?.url ?? releasesUrl;

export const checksum: string | undefined = offeredBuild
  ? (checksums as Record<string, string>)[offeredBuild.version]
  : undefined;

export const homebrewCask: boolean = distribution.homebrewCask;

/** True once the GitHub Sponsors account takes donations (D39); until then the button is hidden. */
export const githubSponsors: boolean = distribution.githubSponsors;

/** The account the VietQR code pays into, as the code itself encodes it (D39). */
export const vietQR: VietQRAccount & { recipient: string; bank: string } = distribution.vietQR;

/**
 * Where the Apple Developer account goal stands (D39): the page shows the status only, never
 * amounts. Once funded, `registeredOn` is the day (`YYYY-MM-DD`) the account was registered.
 */
export const appleDeveloperAccount = distribution.appleDeveloperAccount as
  | { status: "fundraising" }
  | { status: "funded"; registeredOn: string };

const measurements = measurementsFile as {
  engineTests: EngineTests | null;
  heavyLoad: HeavyLoad | null;
};

export const engineTests: EngineTests | undefined = measurements.engineTests ?? undefined;

/** The latest heavy-load run (D42), shown with its build, Mac and date in Why Dấu (docs/internal/Website.md, section 3). */
export const latestHeavyLoad: HeavyLoad | undefined = measurements.heavyLoad ?? undefined;

/** Heavy-load numbers, only when they were measured on the offered build (docs/internal/Website.md, section 7). */
export const heavyLoad: HeavyLoad | undefined =
  latestHeavyLoad && offeredBuild && latestHeavyLoad.tag === offeredBuild.tag
    ? latestHeavyLoad
    : undefined;

const compatibility: CompatibilityEntry[] = [
  ...(compatibilityFile.apps as CompatibilityEntry[]),
  ...((compatibilityFile as { webApps?: CompatibilityEntry[] }).webApps ?? []),
];

const split = splitCompatibility(compatibility);

export const measuredAppCount: number = split.measured;

/** The three groups of measured apps that the stacked bar of "Đo được" counts. */
export const compatibilityCounts = {
  verified: split.verified.length,
  suggested: split.suggested.length,
  unverified: split.unverified.length,
};

/** Names, in `locale`, of the apps labelled "Đề xuất" for underlining (D13). */
export function suggestedAppNames(locale: Locale): string[] {
  return split.suggested.map((app) => displayName(app, locale));
}

/** The measured apps not yet called correct: English name (the key of the reason) and `locale` name. */
export function unverifiedApps(locale: Locale): { key: string; name: string }[] {
  return split.unverified.map((app) => ({
    key: englishName(app),
    name: displayName(app, locale),
  }));
}

const categoryOf: Record<string, string> = appCategoriesFile;

// Runs while the module loads, so a verified app without a category fails the build.
groupByCategory(split.verified, categoryOf, "en");

/** The verified apps by kind of app, names in `locale`. */
export function verifiedAppGroups(locale: Locale): AppGroup[] {
  return groupByCategory(split.verified, categoryOf, locale);
}

/** Names of the verified apps, in the language's alphabetical order. */
export function verifiedApps(locale: Locale): string[] {
  return split.verified
    .map((app) => displayName(app, locale))
    .sort((a, b) => a.localeCompare(b, locale));
}

/** The macOS versions the verified apps were measured on. */
export const verifiedMacOS: string = [...new Set(split.verified.map((app) => app.measuredMacOS))]
  .filter(Boolean)
  .join(", ");

/** Apps labelled "Đề xuất" for underlining (D13), by English name. */
export const suggestedApps: string[] = suggestedAppNames("en");

export const supporters: Supporter[] = supportersFile.supporters as Supporter[];

export const expenses: Expense[] = expensesFile.expenses as Expense[];
