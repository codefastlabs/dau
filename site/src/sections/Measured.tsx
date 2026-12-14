import type { ReactNode } from "react";
import { Section, SectionHeading } from "#components/SectionHeading";
import {
  compatibilityCounts,
  engineTests,
  heavyLoad,
  measuredAppCount,
  suggestedAppNames,
  unverifiedApps,
  type HeavyLoad,
} from "#data/site-data";
import { compatibilityListUrl } from "#links";
import { format, joinList, type Locale } from "#i18n/locale";
import type { Messages } from "#i18n/vi";
import type { SectionProps } from "#sections/context";
import { formatDate, machineLabel } from "#sections/formatting";

interface Metric {
  value: string;
  text: string;
  /** Measurement conditions, shown in small type under the text. */
  conditions?: string;
}

function metrics(load: HeavyLoad, locale: Locale, messages: Messages): Metric[] {
  const t = messages.measured;
  return [
    {
      value: engineTests ? engineTests.cases.toLocaleString(locale) : t.casesPlaceholder,
      text: t.casesText,
    },
    {
      value: `${load.rssMB.toLocaleString(locale)} MB`,
      text: t.rssText,
      conditions: format(t.rssNote, {
        build: load.rssBuild,
        machine: machineLabel(load, messages),
        date: formatDate(load.date, locale),
      }),
    },
  ];
}

/**
 * The three kinds of result, told apart by fill and pattern, never by hue alone: solid Ink,
 * pale Ink, and diagonal stripes. The same classes paint a bar segment and its legend swatch.
 */
const fills = {
  verified: "bg-action text-on-action",
  suggested: "bg-ink-pale text-navy",
  unverified:
    "border-2 border-ink bg-[repeating-linear-gradient(135deg,var(--color-ink)_0_2px,var(--color-card)_2px_6px)] text-ink",
} as const;

type Result = keyof typeof fills;

const results: Result[] = ["verified", "suggested", "unverified"];

/** Segments sit side by side in the order of `results`; the outer ends are rounded. */
const segmentShape: Record<Result, string> = {
  verified: "rounded-l-xl rounded-r-md",
  suggested: "rounded-md",
  unverified: "rounded-l-md rounded-r-xl",
};

/** The measured apps as one bar, a segment per kind of result, wide in proportion to its count. */
function ResultBar({ messages }: { messages: Messages }) {
  const t = messages.measured;
  return (
    <div
      // Drawn in markup, not a picture file, so it takes the image role with a label.
      // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
      role="img"
      aria-label={format(t.barLabel, {
        total: measuredAppCount,
        verified: compatibilityCounts.verified,
        suggested: compatibilityCounts.suggested,
        unverified: compatibilityCounts.unverified,
      })}
      className="flex h-12 gap-[3px]"
    >
      {results.map((result) =>
        compatibilityCounts[result] > 0 ? (
          <div
            key={result}
            aria-hidden="true"
            className={`box-border flex min-w-0 items-center justify-center text-lg font-extrabold ${fills[result]} ${segmentShape[result]}`}
            style={{ flex: `${compatibilityCounts[result]} 1 0` }}
          >
            {result === "unverified" ? (
              <span className="inline-flex h-[26px] min-w-[26px] items-center justify-center rounded-full bg-card text-base">
                {compatibilityCounts[result]}
              </span>
            ) : (
              compatibilityCounts[result]
            )}
          </div>
        ) : null,
      )}
    </div>
  );
}

function LegendItem({
  result,
  title,
  children,
}: {
  result: Result;
  title: string;
  children: ReactNode;
}) {
  return (
    <div className="flex min-w-0 flex-col gap-1.5">
      <div className="flex items-center gap-2.5">
        <span
          aria-hidden="true"
          className={`box-border h-[18px] w-8 flex-none rounded-[5px] ${fills[result]}`}
        />
        <span className="text-[32px] leading-none font-extrabold text-ink">
          {compatibilityCounts[result]}
        </span>
      </div>
      <span className="text-[15px] leading-[1.35] font-bold text-charcoal">{title}</span>
      <p className="m-0 text-[clamp(16px,1.33vw,17px)] leading-normal text-slate">{children}</p>
    </div>
  );
}

/** Why each measured app that is neither verified nor suggested is not called correct yet. */
function unverifiedReasons(locale: Locale, messages: Messages): ReactNode {
  const reasons: Record<string, string> = messages.measured.unverifiedReasons;
  return unverifiedApps(locale).map(({ key, name }) => {
    const reason = reasons[key];
    // A measured app that is not verified needs its reason written, or it drops off the page.
    if (!reason) throw new Error(`messages.measured.unverifiedReasons has no reason for ${key}`);
    return (
      <span key={key}>
        <b>{name}:</b> {reason}{" "}
      </span>
    );
  });
}

function ResultLegend({ locale, messages }: { locale: Locale; messages: Messages }) {
  const t = messages.measured;
  return (
    <div className="grid grid-cols-1 gap-6 min-[900px]:grid-cols-3">
      <LegendItem result="verified" title={t.verifiedLegendTitle}>
        {t.verifiedLegendText}
      </LegendItem>
      <LegendItem result="suggested" title={t.suggestedLegendTitle}>
        {format(t.suggestedLegendText, { apps: joinList(suggestedAppNames(locale), locale) })}
      </LegendItem>
      <LegendItem result="unverified" title={t.unverifiedLegendTitle}>
        {unverifiedReasons(locale, messages)}
      </LegendItem>
    </div>
  );
}

/**
 * 7. Measured: shown only once the offered build has heavy-load numbers (docs/internal/Website.md,
 * section 7), so the page never opens on a row of empty slots.
 */
export function Measured({ locale, messages }: SectionProps) {
  if (!heavyLoad) return null;
  const t = messages.measured;
  const items = metrics(heavyLoad, locale, messages);
  return (
    <Section id="measured">
      <SectionHeading
        eyebrow={t.eyebrow}
        title={t.title}
        titleTail={t.titleTail}
        lead={t.lead}
        leadWidth="max-w-[680px]"
      />
      <div className="flex flex-col gap-4">
        <div
          data-reveal
          className="flex flex-col gap-7 rounded-[28px] border border-ink/8 bg-card p-[clamp(20px,4vw,48px)]"
        >
          <div className="flex flex-wrap items-center gap-x-8 gap-y-3">
            <span className="text-[clamp(56px,7vw,88px)] leading-none font-extrabold tracking-[-2px] text-ink">
              {measuredAppCount}
            </span>
            <div className="flex min-w-0 flex-[1_1_280px] flex-col gap-2.5">
              <span className="text-xl leading-[1.45] font-semibold text-charcoal">
                {format(t.appCountText, compatibilityCounts)}
              </span>
              <a
                href={compatibilityListUrl}
                className="text-[15px] font-semibold text-ink underline"
              >
                {t.appCountLink}
              </a>
            </div>
          </div>
          <ResultBar messages={messages} />
          <ResultLegend locale={locale} messages={messages} />
        </div>
        <div
          data-reveal
          className="grid grid-cols-1 gap-px overflow-hidden rounded-[20px] border border-ink/8 bg-ink/8 min-[641px]:grid-cols-2"
        >
          {items.map((item) => (
            <div key={item.text} className="flex min-w-0 flex-col gap-1.5 bg-card px-[22px] py-5">
              <span className="text-[22px] font-extrabold text-ink">{item.value}</span>
              <span className="text-sm leading-normal text-slate">{item.text}</span>
              {item.conditions ? (
                <span className="text-[13px] leading-normal text-muted">{item.conditions}</span>
              ) : null}
            </div>
          ))}
        </div>
      </div>
    </Section>
  );
}
