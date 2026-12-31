import type { CSSProperties, ReactNode } from "react";
import { AppFinder } from "#components/AppFinder";
import { ResultMark } from "#components/ResultMark";
import { Section, SectionHeading } from "#components/SectionHeading";
import {
  appListUpdated,
  compatibilityCounts,
  measuredAppCount,
  measuredAppGroups,
  releaseRuns,
  underlinedWebApps,
  untestedApps,
  verifiedMacOS,
} from "#data/site-data";
import type { AppCategory, AppResult } from "#data/compatibility";
import { format, joinList } from "#i18n/locale";
import { compatibilityListUrl, reportTypingUrl } from "#links";
import type { SectionProps } from "#sections/context";
import { formatDate } from "#sections/formatting";

/** The strokes of each icon on a 24 px grid. */
const categoryIcons: Record<AppCategory, ReactNode> = {
  browsers: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="M3 12h18" />
      <path d="M12 3c3 3 3 15 0 18" />
      <path d="M12 3c-3 3-3 15 0 18" />
    </>
  ),
  messaging: <path d="M4 5h16v11H9l-5 4z" />,
  documents: (
    <>
      <path d="M6 3h8l4 4v14H6z" />
      <path d="M14 3v4h4" />
      <path d="M9 12h6" />
      <path d="M9 16h6" />
    </>
  ),
  codeEditors: (
    <>
      <path d="M8 7l-5 5 5 5" />
      <path d="M16 7l5 5-5 5" />
      <path d="M14 4l-4 16" />
    </>
  ),
  terminals: (
    <>
      <path d="M3 5h18v14H3z" />
      <path d="M7 10l3 2.5L7 15" />
      <path d="M13 15h4" />
    </>
  ),
  design: (
    <>
      <path d="M4 20l1-4L16 5l3 3L8 19z" />
      <path d="M14 7l3 3" />
    </>
  ),
  other: (
    <>
      <path d="M4 4h6v6H4z" />
      <path d="M14 4h6v6h-6z" />
      <path d="M4 14h6v6H4z" />
      <path d="M14 14h6v6h-6z" />
    </>
  ),
};

const noteStyle: Record<AppResult, string> = {
  right: "sr-only",
  underline: "block text-[13px] leading-[1.45] font-normal text-slate",
};

/** A name keeps to one line, so a sentence never breaks inside "Google Docs". */
const onOneLine = (name: string): string => name.replaceAll(" ", "\u00a0");

const card = "flex min-w-0 flex-col rounded-[20px] p-[18px] min-[560px]:p-5";

/** Whether Dấu types right in the reader's apps: every app it was typed in, by kind, with its result. */
export function Measured({ locale, messages }: SectionProps) {
  const t = messages.measured;
  const underlinedInBrowser = underlinedWebApps(locale).map(onOneLine);
  return (
    <Section id="measured" className="bg-mist">
      <SectionHeading
        balanced
        eyebrow={t.eyebrow}
        title={t.title}
        titleTail={t.titleTail}
        lead={`${format(t.lead, {
          total: measuredAppCount,
          right: compatibilityCounts.verified,
          underline: compatibilityCounts.underlined,
        })}.`}
      />
      <AppFinder locale={locale} messages={messages} />
      <ul
        data-reveal
        className="m-0 grid list-none grid-cols-1 gap-4 p-0 min-[560px]:grid-cols-2 min-[1024px]:grid-cols-4"
      >
        {measuredAppGroups(locale).map(({ category, apps }) => (
          <li key={category} className={`${card} gap-4 border border-ink/8 bg-card`}>
            <div className="flex items-center gap-2.5 text-base leading-tight font-bold text-ink">
              <span className="flex h-8 w-8 flex-none items-center justify-center rounded-[9px] bg-ink/8">
                <svg
                  aria-hidden="true"
                  width="20"
                  height="20"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  {categoryIcons[category]}
                </svg>
              </span>
              {t.categories[category]}
            </div>
            <ul className="m-0 grid list-none grid-cols-[repeat(auto-fill,minmax(132px,1fr))] gap-x-2 gap-y-3 p-0">
              {apps.map(({ name, result }, index) => (
                <li
                  key={name}
                  style={{ "--order": index } as CSSProperties}
                  className="flex min-w-0 items-start gap-2 text-[15px] leading-[1.35] font-medium text-charcoal min-[560px]:gap-[9px] min-[560px]:text-base min-[560px]:leading-[1.35]"
                >
                  <ResultMark result={result} className="sign-fills mt-px" />
                  <span className="min-w-0">
                    {name}
                    <span className={noteStyle[result]}>
                      {result === "right" ? `: ${t.right}` : t[result]}
                    </span>
                  </span>
                </li>
              ))}
            </ul>
          </li>
        ))}
        <li className={`${card} gap-2.5 border-[1.5px] border-dashed border-ink/30`}>
          <span className="text-base leading-tight font-bold text-ink">{t.untestedTitle}</span>
          <p className="m-0 text-[15px] leading-normal text-slate">
            {format(t.untestedText, {
              apps: untestedApps.map(({ name, label }) => label?.[locale] ?? name).join(", "),
            })}
          </p>
          <a href={reportTypingUrl} className="text-[15px] font-bold text-ink underline">
            {t.reportLink}
          </a>
        </li>
      </ul>
      <div data-reveal className="flex max-w-[760px] flex-col gap-2">
        <p className="m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.55] text-slate">
          {t.underlineBefore}
          <span lang="vi" className="border-b-2 border-ink pb-px font-semibold text-charcoal">
            Việt
          </span>
          {t.underlineAfter}
          {underlinedInBrowser.length > 0 &&
            format(t.underlineInBrowser, { apps: joinList(underlinedInBrowser, locale) })}
        </p>
        <p className="m-0 text-sm leading-normal text-muted">
          {format(t.conditions, { macOS: verifiedMacOS, date: formatDate(appListUpdated, locale) })}{" "}
          <a
            href={releaseRuns ? "#tests" : compatibilityListUrl}
            className="font-bold text-ink underline"
          >
            {t.conditionsLink}
          </a>
        </p>
      </div>
    </Section>
  );
}
