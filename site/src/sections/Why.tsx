import { PauseButton } from "#components/PauseButton";
import type { ReactNode } from "react";
import { Section, SectionHeading } from "#components/SectionHeading";
import {
  latestHeavyLoad,
  verifiedAppGroups,
  verifiedApps,
  verifiedMacOS,
  type HeavyLoad,
} from "#data/site-data";
import type { AppCategory } from "#data/compatibility";
import { format, joinList, type Locale } from "#i18n/locale";
import type { Messages } from "#i18n/vi";
import { ThreeWays } from "#models/ThreeWays";
import type { SectionProps } from "#sections/context";
import { formatDate, machineLabel } from "#sections/formatting";

/** One refresh of a 60 Hz screen, in milliseconds. */
const frameMs = 1000 / 60;

/** The refresh time as the language writes it: 16,7 or 16.7. */
const frameLabel = (locale: Locale) => frameMs.toLocaleString(locale, { maximumFractionDigits: 1 });

/** Dấu on a busy Mac: the p99 of the latest heavy-load run, rounded up to a whole ms (D42). */
function BusyText({
  load,
  locale,
  messages,
}: {
  load: HeavyLoad | undefined;
  locale: Locale;
  messages: Messages;
}) {
  const t = messages.why;
  return (
    <div className="flex min-w-0 flex-col gap-1.5">
      <span className="text-xs font-bold tracking-[1px] text-ink-soft uppercase">
        {t.busyEyebrow}
      </span>
      <span className="text-[34px] leading-[1.1] font-extrabold tracking-[-0.5px] text-ink">
        {load ? format(t.busyValue, { ms: Math.floor(load.p99Ms) + 1 }) : t.busyPlaceholder}
      </span>
      {load ? (
        <>
          <p className="m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.55] text-iron">
            {format(t.busyText, {
              apps: joinList(load.apps, locale),
              frame: frameLabel(locale),
            })}
          </p>
          <p className="m-0 mt-1 text-[13px] leading-normal text-muted">
            {format(t.busyConditions, {
              date: formatDate(load.date, locale),
              machine: machineLabel(load, messages),
              build: load.p99Build,
            })}
          </p>
        </>
      ) : null}
    </div>
  );
}

/** The p99 and one screen refresh as two bars on the same scale: the bar's width is p99 / refresh. */
function FrameScale({
  load,
  locale,
  messages,
}: {
  load: HeavyLoad;
  locale: Locale;
  messages: Messages;
}) {
  const t = messages.why;
  const dauShare = Math.min(load.p99Ms / frameMs, 1);
  const ms = Math.floor(load.p99Ms) + 1;
  return (
    <div
      // Drawn in markup, not a picture file, so it takes the image role with a label.
      // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
      role="img"
      aria-label={format(t.scaleLabel, { ms, frame: frameLabel(locale) })}
      className="flex min-w-0 flex-col gap-3.5"
    >
      <div className="flex flex-col gap-1.5" aria-hidden="true">
        <span className="text-[13px] font-semibold text-charcoal">{t.scaleDau}</span>
        <div className="flex items-center gap-2.5">
          <div
            className="h-7 flex-none rounded-md bg-ink"
            style={{ width: `${(dauShare * 100).toFixed(2)}%` }}
          />
          <span className="text-[15px] font-extrabold whitespace-nowrap text-ink">
            {format(t.busyValue, { ms })}
          </span>
        </div>
      </div>
      <div className="flex flex-col gap-1.5" aria-hidden="true">
        <span className="text-[13px] font-semibold text-charcoal">{t.scaleFrame}</span>
        <div className="box-border flex h-7 items-center justify-end rounded-md border border-ink/35 bg-frame-fill px-2.5 text-[15px] font-extrabold text-ink">
          {frameLabel(locale)} ms
        </div>
      </div>
      <div
        className="flex justify-between border-t border-ink/25 pt-1 text-xs text-muted"
        aria-hidden="true"
      >
        <span>0 ms</span>
        <span>{t.scaleAxis}</span>
        <span>{frameLabel(locale)} ms</span>
      </div>
    </div>
  );
}

function CategoryIcon({ children }: { children: ReactNode }) {
  return (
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
        className="text-ink"
      >
        {children}
      </svg>
    </span>
  );
}

const categoryIcons: Record<AppCategory, ReactNode> = {
  browsers: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="M3 12h18" />
      <path d="M12 3c3 3 3 15 0 18" />
      <path d="M12 3c-3 3-3 15 0 18" />
    </>
  ),
  codeEditors: (
    <>
      <path d="M8 7l-5 5 5 5" />
      <path d="M16 7l5 5-5 5" />
      <path d="M14 4l-4 16" />
    </>
  ),
  aiAssistants: (
    <>
      <path d="M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9z" />
      <path d="M19 15v4" />
      <path d="M17 17h4" />
    </>
  ),
  documents: (
    <>
      <path d="M6 3h8l4 4v14H6z" />
      <path d="M14 3v4h4" />
      <path d="M9 12h6" />
      <path d="M9 16h6" />
    </>
  ),
  messaging: <path d="M4 5h16v11H9l-5 4z" />,
};

/** The verified apps in groups by kind of app (docs/internal/Website.md, section 3). */
function VerifiedApps({ locale, messages }: { locale: Locale; messages: Messages }) {
  const t = messages.why;
  return (
    <div className="flex flex-col gap-3.5">
      <span className="text-[15px] font-bold text-charcoal">
        {format(t.verifiedTitle, {
          count: verifiedApps(locale).length,
          macOS: verifiedMacOS,
        })}
      </span>
      <ul className="m-0 grid list-none grid-cols-1 gap-4 p-0 min-[560px]:grid-cols-2 min-[1024px]:grid-cols-5">
        {verifiedAppGroups(locale).map(({ category, apps }) => (
          <li
            key={category}
            className="flex min-w-0 flex-col gap-3 rounded-[20px] border border-ink/8 bg-card p-[18px]"
          >
            <div className="flex items-center gap-2.5 text-[15px] font-bold text-ink">
              <CategoryIcon>{categoryIcons[category]}</CategoryIcon>
              {t.categories[category]}
              <span className="ml-auto text-[13px] font-semibold text-muted">{apps.length}</span>
            </div>
            <ul className="m-0 flex list-none flex-wrap gap-1.5 p-0">
              {apps.map((app) => (
                <li
                  key={app}
                  className="box-content inline-flex h-[26px] items-center rounded-full border border-ink/12 bg-linen px-2.5 text-[13px] whitespace-nowrap text-iron"
                >
                  {app}
                </li>
              ))}
            </ul>
          </li>
        ))}
      </ul>
    </div>
  );
}

/** 3. Why Dấu: three kinds of input methods on the same four keys (N3, D13). */
export function Why({ locale, messages }: SectionProps) {
  const t = messages.why;
  return (
    <Section id="why" className="bg-mist">
      <SectionHeading eyebrow={t.eyebrow} title={t.title} titleTail={t.titleTail} lead={t.lead} />
      <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,300px),1fr))] items-stretch gap-5">
        <ThreeWays messages={messages} />
        <div className="col-[1/-1] -my-3 flex justify-end">
          <PauseButton messages={messages} />
        </div>
        <div className="col-[1/-1] flex min-w-0 flex-col gap-10">
          <div
            data-reveal
            className={`grid grid-cols-1 items-center gap-x-10 gap-y-6 rounded-[20px] border border-ink/12 bg-card px-7 py-6 ${latestHeavyLoad ? "min-[860px]:grid-cols-2" : ""}`}
          >
            <BusyText load={latestHeavyLoad} locale={locale} messages={messages} />
            {latestHeavyLoad ? (
              <FrameScale load={latestHeavyLoad} locale={locale} messages={messages} />
            ) : null}
          </div>
          <VerifiedApps locale={locale} messages={messages} />
        </div>
      </div>
    </Section>
  );
}
