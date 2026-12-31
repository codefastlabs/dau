import { useEffect, useRef, useState, type ReactNode } from "react";
import { HomeHeading, homePadding } from "#components/HomeHeading";
import { ResultMark, type Result } from "#components/ResultMark";
import { findApps, type SearchableApp, type SearchResult } from "#data/app-search";
import {
  appListUpdated,
  howItWorksPath,
  releaseRuns,
  searchableApps,
  verifiedMacOS,
} from "#data/site-data";
import { format, localizedPath } from "#i18n/locale";
import { compatibilityListUrl, reportTypingUrl } from "#links";
import type { SectionProps } from "#sections/context";
import { formatDate } from "#sections/formatting";

const signOf: Record<SearchResult, Result> = {
  right: "right",
  underline: "underline",
  underlineInBrowser: "underline",
  untested: "untested",
};

/** Names in a row that breaks only after a dot: never inside "Google Docs", never before the dot. */
const inARow = (apps: readonly SearchableApp[]): string =>
  apps.map(({ name }) => name.replaceAll(" ", "\u00a0")).join("\u00a0· ");

const row = "flex items-center gap-4 rounded-[20px] bg-card px-6 py-5 text-left";

function List({ sign, title, apps }: { sign: Result; title: string; apps: SearchableApp[] }) {
  return (
    <div className="flex min-w-0 flex-col gap-2.5">
      <h3 className="m-0 flex items-center gap-2.5 text-lg font-bold text-ink">
        <ResultMark result={sign} className="size-7" />
        {title}
      </h3>
      <p className="m-0 text-base leading-[1.75] text-slate">{inARow(apps)}</p>
    </div>
  );
}

/** Whether Dấu types right in the reader's own apps: a search first, then every app by result (D13). */
export function AppSearch({ locale, messages }: SectionProps) {
  const t = messages.appSearch;
  const [query, setQuery] = useState("");
  const input = useRef<HTMLInputElement>(null);
  // A reader can type before the page's script runs; the search picks that text up.
  useEffect(() => setQuery(input.current?.value ?? ""), []);
  const apps = searchableApps(locale);
  const withSign = (sign: Result) => apps.filter(({ result }) => signOf[result] === sign);
  const right = withSign("right");
  const underline = withSign("underline");
  const searching = query.trim() !== "";
  const hits = findApps(apps, query);
  let results: ReactNode = null;
  if (hits.length > 0) {
    results = hits.map(({ name, result }) => (
      <div key={name} className={row}>
        <ResultMark result={signOf[result]} className="size-7" />
        <span className="flex min-w-0 flex-col gap-0.5">
          <strong className="text-xl font-bold text-charcoal">{name}</strong>
          <span className="text-base leading-[1.45] text-slate">{t[result]}</span>
        </span>
      </div>
    ));
  } else if (searching) {
    results = (
      <p className={`${row} m-0 block text-[17px] leading-normal text-slate`}>
        {t.noneBefore}
        <a href={reportTypingUrl} className="font-bold text-ink underline">
          {t.noneLink}
        </a>
        .
      </p>
    );
  }
  return (
    <section id="measured" className="bg-mist">
      <div
        className={`mx-auto box-border flex max-w-[1168px] flex-col items-center gap-[clamp(44px,5.4vw,72px)] ${homePadding}`}
      >
        <div className="flex w-full max-w-[720px] flex-col items-center gap-7 text-center">
          <HomeHeading title={t.title} className="min-[641px]:whitespace-nowrap" />
          <div className="relative w-full">
            <svg
              width="26"
              height="26"
              viewBox="0 0 24 24"
              fill="none"
              strokeWidth="2.2"
              strokeLinecap="round"
              aria-hidden="true"
              className="absolute top-1/2 left-[26px] -translate-y-1/2 stroke-ink"
            >
              <circle cx="10.5" cy="10.5" r="6.5" />
              <path d="M15.5 15.5 21 21" />
            </svg>
            <input
              ref={input}
              type="search"
              value={query}
              onChange={(event) => setQuery(event.target.value)}
              aria-label={t.label}
              placeholder={t.placeholder}
              autoComplete="off"
              spellCheck={false}
              className="box-border h-[clamp(64px,6.4vw,80px)] w-full appearance-none rounded-full border-2 border-ink bg-field pr-7 pl-[66px] font-sans text-[clamp(18px,2vw,24px)] font-semibold text-charcoal placeholder:font-medium placeholder:text-muted placeholder:opacity-100 [&::-webkit-search-cancel-button]:hidden"
            />
          </div>
          {searching ? null : (
            <div className="flex flex-wrap justify-center gap-2.5">
              {t.suggestions.map((name) => (
                <button
                  key={name}
                  type="button"
                  onClick={() => setQuery(name)}
                  className="min-h-11 cursor-pointer rounded-full border-0 bg-ink/8 px-[18px] font-sans text-base font-semibold text-ink"
                >
                  {name}
                </button>
              ))}
            </div>
          )}
          <div aria-live="polite" className="flex w-full flex-col gap-2.5 empty:hidden">
            {results}
          </div>
        </div>
        <div className="grid w-full grid-cols-1 gap-9 min-[948px]:grid-cols-[minmax(0,2fr)_minmax(0,1fr)_minmax(0,1fr)] min-[948px]:gap-10">
          <List sign="right" title={format(t.rightTitle, { count: right.length })} apps={right} />
          <List
            sign="underline"
            title={format(t.underlineTitle, { count: underline.length })}
            apps={underline}
          />
          <List sign="untested" title={t.untestedTitle} apps={withSign("untested")} />
        </div>
        <p className="m-0 text-center text-[15px] leading-relaxed text-muted">
          {format(messages.measured.conditions, {
            macOS: verifiedMacOS,
            date: formatDate(appListUpdated, locale),
          })}{" "}
          <a
            href={
              releaseRuns ? `${localizedPath(howItWorksPath, locale)}#tests` : compatibilityListUrl
            }
            className="font-bold text-ink underline"
          >
            {t.conditionsLink}
          </a>
        </p>
      </div>
    </section>
  );
}
