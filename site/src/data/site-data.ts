// Every number and promise on the page, read at build time from files in the repository
// (docs/internal/research/WebsiteStack.md, "Dữ liệu lúc build"). A value without data stays undefined,
// and the page shows the bracketed slot instead (N5).

import compatibilityFile from "../../../Apps/Dau/Resources/CompatibilityList.json" with { type: "json" };
import supportersFile from "../../../Apps/Dau/Resources/Supporters.json" with { type: "json" };
import appcastXml from "#site/appcast.xml?raw";
import { localizedPath, type Locale } from "#i18n/locale";
import { releasesUrl } from "#links";
import type { VietQRAccount } from "#data/viet-qr";
import { parseAppcast, selectItem, type AppcastItem } from "#data/appcast";
import checksums from "#data/checksums.json" with { type: "json" };
import distribution from "#data/distribution.json" with { type: "json" };
import expensesFile from "#data/expenses.json" with { type: "json" };
import measurementsFile from "#data/measurements.json" with { type: "json" };
import typingPaceFile from "#data/typing-pace.json" with { type: "json" };
import untestedAppsFile from "#data/untested-apps.json" with { type: "json" };
import type { CaseResults } from "#data/typing-results";
import appAliasesFile from "#data/app-aliases.json" with { type: "json" };
import appCategoriesFile from "#data/app-categories.json" with { type: "json" };
import type { SearchableApp } from "#data/app-search";
import {
  displayName,
  englishName,
  groupByCategory,
  needsUnderline,
  splitCompatibility,
  type AppGroup,
  type CompatibilityEntry,
} from "#data/compatibility";

/** The Mac, day and commit of a run, and the release tag it was made for (null when for none). */
interface Run {
  tag: string | null;
  machine: string;
  macOS: string;
  date: string;
  commit: string;
}

/** The heavy-load run (D42), written by scripts/release/record-measurements.sh. */
export interface HeavyLoad extends Run {
  /** Display names of the apps the run typed in, idle and under load; their text was right in every cell. */
  apps: string[];
  /** Every key Dấu handled in the run, idle and under load, as one sample. */
  keys: number;
  p99Ms: number;
  slowestMs: number;
  rssMB: number;
}

/** The full typing run, written by scripts/release/record-typing.sh. */
export interface TypingRun extends Run {
  cases: CaseResults;
}

/** The pause between two keys of a person typing (docs/internal/Compatibility.md, section 4.2). */
export interface TypingPace {
  /** One pause in ten is shorter than this. */
  p10Ms: number;
  pauses: number;
  machine: string;
  date: string;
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

/** The page a download button opens (sections/Downloading.tsx), without its mark. */
export const downloadingPath = "/downloading";

/** The pages behind the home page, each holding the detail of one thing the home page says. */
export const howItWorksPath = "/how-it-works";
export const privacyPath = "/privacy";
export const guidePath = "/guide";
export const supportPath = "/support";

/** On the address, tells the page that a button of the site opened it and the download may start. */
export const startMark = "#start";

/** Where a download button leads: the page that starts the download, or the releases while there is no build. */
export const downloadHref = (locale: Locale): string =>
  offeredBuild ? localizedPath(downloadingPath, locale) + startMark : releasesUrl;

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
  typing: TypingRun | null;
};

export const engineTests: EngineTests | undefined = measurements.engineTests ?? undefined;

/** Both runs, only when they were made on the offered build (docs/internal/Website.md, "Gõ thử"). */
export const releaseRuns: { load: HeavyLoad; typing: TypingRun } | undefined = (() => {
  const { heavyLoad: load, typing } = measurements;
  const tag = offeredBuild?.tag;
  return tag && load?.tag === tag && typing?.tag === tag ? { load, typing } : undefined;
})();

export const typingPace: TypingPace = typingPaceFile;

const webApps = compatibilityFile.webApps as CompatibilityEntry[];
const compatibility: CompatibilityEntry[] = [
  ...(compatibilityFile.apps as CompatibilityEntry[]),
  ...webApps,
];

const split = splitCompatibility(compatibility);

export const measuredAppCount: number = split.measured;

/** How many measured apps type right in place, and how many need underlining. */
export const compatibilityCounts = {
  verified: split.verified.length,
  underlined: split.underlined.length,
};

const categoryOf: Record<string, string> = appCategoriesFile;

// Runs while the module loads, so a measured app without a category fails the build.
groupByCategory(compatibility, categoryOf, "en");

/** The measured apps by kind of app, names in `locale`. */
export function measuredAppGroups(locale: Locale): AppGroup[] {
  return groupByCategory(compatibility, categoryOf, locale);
}

/** Names, in `locale`, of the web pages that need underlining: it is turned on for their browser. */
export function underlinedWebApps(locale: Locale): string[] {
  return webApps.filter(needsUnderline).map((app) => displayName(app, locale));
}

/** Well-known apps nobody has typed in yet, by the name docs/internal/Compatibility.md gives them. */
export interface UntestedApp {
  name: string;
  label?: Record<Locale, string>;
}

export const untestedApps: readonly UntestedApp[] = untestedAppsFile;

const aliasesOf: Record<string, string[]> = appAliasesFile;

/** Every app the page can say something about, in the order of the lists: measured, then untested. */
export function searchableApps(locale: Locale): SearchableApp[] {
  const english = new Map(
    compatibility.map((entry) => [displayName(entry, locale), englishName(entry)]),
  );
  const inBrowser = new Set(underlinedWebApps(locale));
  const measured = measuredAppGroups(locale).flatMap(({ apps }) =>
    apps.map(({ name, result }): SearchableApp => {
      const key = english.get(name) ?? name;
      return {
        name,
        result: result === "underline" && inBrowser.has(name) ? "underlineInBrowser" : result,
        aliases: [key, ...(aliasesOf[key] ?? [])],
      };
    }),
  );
  const untested = untestedApps.map(({ name, label }): SearchableApp => ({
    name: label?.[locale] ?? name,
    result: "untested",
    aliases: [name, ...(aliasesOf[name] ?? [])],
  }));
  return [...measured, ...untested];
}

/** The day the list was last changed. */
export const appListUpdated: string = compatibilityFile.updated;

/** The macOS versions the verified apps were measured on. */
export const verifiedMacOS: string = [...new Set(split.verified.map((app) => app.measuredMacOS))]
  .filter(Boolean)
  .join(", ");

export const supporters: Supporter[] = supportersFile.supporters as Supporter[];

export const expenses: Expense[] = expensesFile.expenses as Expense[];
