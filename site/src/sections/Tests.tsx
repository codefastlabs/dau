import type { ReactNode } from "react";
import { ResultMark } from "#components/ResultMark";
import { Section, SectionHeading } from "#components/SectionHeading";
import {
  engineTests,
  releaseRuns,
  typingPace,
  type HeavyLoad,
  type TypingRun,
} from "#data/site-data";
import { busySample, momentResults, typedPlaces } from "#data/typing-results";
import { format, joinList, type Locale } from "#i18n/locale";
import type { Messages } from "#i18n/vi";
import { compatibilityListUrl } from "#links";
import type { SectionProps } from "#sections/context";
import { emphasize } from "#sections/emphasize";
import { formatDate, machineLabel } from "#sections/formatting";

const card = "rounded-[28px] border border-ink/8 bg-card p-[clamp(20px,3.6vw,40px)]";
const smallPrint = "m-0 text-sm leading-[1.55] text-pretty text-muted";

/** The text of `key`; a moment or a place the run has and the dictionary lacks fails the build. */
function named(names: Record<string, string>, key: string): string {
  const name = names[key];
  if (!name) throw new Error(`messages.tests has no name for ${key}`);
  return name;
}

/** Milliseconds with one decimal, rounded up: a figure on the page is never better than the measured one. */
const milliseconds = (value: number, locale: Locale) =>
  (Math.ceil(value * 10) / 10).toLocaleString(locale, { maximumFractionDigits: 1 });

/** One moment in which text easily breaks: a sentence typed through it, and in how many places it came out right. */
function Moment({
  label,
  sample,
  allRight,
  count,
  note,
}: {
  label: string;
  sample: string;
  allRight: boolean;
  count: string;
  note?: string;
}) {
  return (
    <li className="grid grid-cols-1 items-center gap-x-6 gap-y-2 border-t border-ink/10 py-[15px] first:border-t-0 first:pt-0 min-[620px]:grid-cols-[minmax(0,1fr)_190px] min-[1024px]:grid-cols-[minmax(0,1fr)_172px] min-[1024px]:items-start min-[1024px]:gap-5 min-[1024px]:nth-2:border-t-0 min-[1024px]:nth-2:pt-0">
      <div>
        <span className="block text-[17px] leading-[1.4] font-bold text-charcoal">{label}</span>
        <span lang="vi" className="mt-0.5 block text-base leading-[1.45] text-slate">
          “{sample}”
        </span>
      </div>
      <div className="flex items-start gap-2.5">
        <ResultMark result={allRight ? "right" : "partly"} className="mt-0.5" />
        <div>
          <span className="text-[17px] leading-[1.4] font-bold text-ink tabular-nums">{count}</span>
          {note ? (
            <span className="ml-2 text-sm leading-[1.45] text-slate min-[620px]:ml-0 min-[620px]:block">
              {note}
            </span>
          ) : null}
        </div>
      </div>
    </li>
  );
}

function Moments({
  load,
  typing,
  locale,
  messages,
}: {
  load: HeavyLoad;
  typing: TypingRun;
  locale: Locale;
  messages: Messages;
}) {
  const t = messages.tests;
  const moments = momentResults(typing.cases);
  const placeCount = typedPlaces(typing.cases).length;
  const redoFailsInNotes = moments.some(
    ({ id, places }) =>
      id === "undoRedo" && places.some(({ app, right }) => app === "notes" && !right),
  );
  const dates = [...new Set([typing.date, load.date])].sort();
  return (
    <div data-reveal className={card}>
      <ul className="m-0 list-none p-0 min-[1024px]:grid min-[1024px]:grid-cols-2 min-[1024px]:gap-x-14">
        {moments.map(({ id, sample, places }) => {
          const wrong = places.filter(({ right }) => !right).map(({ app }) => named(t.places, app));
          const notTyped = placeCount - places.length;
          const notes = [
            wrong.length > 0 ? format(t.wrongIn, { apps: joinList(wrong, locale) }) : "",
            notTyped > 0 ? format(t.notTyped, { count: notTyped }) : "",
          ].filter(Boolean);
          return (
            <Moment
              key={id}
              label={named(t.moments, id)}
              sample={sample}
              allRight={wrong.length === 0}
              count={format(t.rightCount, {
                right: places.length - wrong.length,
                total: places.length,
              })}
              note={notes.join(", ")}
            />
          );
        })}
        <Moment
          label={t.moments.busy}
          sample={busySample}
          allRight
          count={format(t.rightCount, { right: load.apps.length, total: load.apps.length })}
          note={load.apps.map((app) => app.replaceAll(" ", "\u00a0")).join(", ")}
        />
      </ul>
      <p className={`${smallPrint} mt-4 border-t border-ink/10 pt-[18px]`}>
        {redoFailsInNotes ? `${t.undoRedoReason} ` : ""}
        {format(t.typedOn, {
          date: joinList(
            dates.map((date) => formatDate(date, locale)),
            locale,
          ),
          machine: machineLabel(typing, messages),
        })}
      </p>
    </div>
  );
}

function Key({ children }: { children: ReactNode }) {
  return (
    <span className="box-border inline-flex h-[38px] min-w-10 items-center justify-center rounded-[9px] border border-b-[3px] border-ink/20 bg-keycap px-3 text-[15px] font-bold text-charcoal">
      {children}
    </span>
  );
}

/** Dấu's slowest key drawn to scale inside the pause between two keys of a person typing fast. */
function Speed({
  load,
  locale,
  messages,
}: {
  load: HeavyLoad;
  locale: Locale;
  messages: Messages;
}) {
  const t = messages.tests;
  const slowest = milliseconds(load.slowestMs, locale);
  const pause = typingPace.p10Ms.toLocaleString(locale);
  return (
    <div
      data-reveal
      className={`${card} grid grid-cols-1 items-start gap-x-12 gap-y-[22px] min-[900px]:grid-cols-[minmax(0,1fr)_minmax(0,1.15fr)]`}
    >
      <div>
        <h3 className="m-0 text-[clamp(20px,1.9vw,24px)] leading-[1.3] font-extrabold text-balance text-ink">
          {t.speedTitle}
        </h3>
        <p className="m-0 mt-2.5 text-[clamp(16px,1.33vw,17px)] leading-[1.55] text-slate">
          {format(t.speedText, {
            keys: load.keys.toLocaleString(locale),
            slowest,
            p99: milliseconds(load.p99Ms, locale),
          })}
        </p>
      </div>
      <div
        // Drawn in markup, not a picture file, so it takes the image role with a label.
        // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
        role="img"
        aria-label={format(t.speedLabel, { pause, slowest })}
        className="min-[900px]:col-start-2 min-[900px]:row-span-2 min-[900px]:row-start-1"
      >
        <div className="mb-2.5 flex justify-between">
          <Key>j</Key>
          <Key>Space</Key>
        </div>
        <div className="h-10 overflow-hidden rounded-lg bg-ink-mist">
          <div
            className="h-full rounded-r bg-ink"
            style={{ width: `${((load.slowestMs / typingPace.p10Ms) * 100).toFixed(2)}%` }}
          />
        </div>
        <div className="mt-2.5 flex justify-between gap-5 text-[15px] leading-[1.4] text-slate">
          <span>
            <span className="block text-[22px] font-extrabold text-ink">{slowest} ms</span>
            {t.slowest}
          </span>
          <span className="text-right">
            <span className="block text-[22px] font-extrabold text-ink">{pause} ms</span>
            {t.pause}
          </span>
        </div>
      </div>
      <p className={smallPrint}>
        {format(t.speedConditions, {
          date: formatDate(load.date, locale),
          machine: machineLabel(load, messages),
          pause,
        })}
      </p>
    </div>
  );
}

/**
 * How Dấu holds up where text breaks easily, and how fast it is. Hidden until the build on offer
 * has both of its runs.
 */
export function Tests({ locale, messages }: SectionProps) {
  const t = messages.tests;
  if (!releaseRuns) return null;
  const { load, typing } = releaseRuns;
  const places = typedPlaces(typing.cases).map((app) => named(t.places, app));
  return (
    <Section id="tests" className="bg-mist">
      <SectionHeading
        balanced
        eyebrow={t.eyebrow}
        title={t.title}
        titleTail={t.titleTail}
        lead={format(t.lead, { count: places.length, places: joinList(places, locale) })}
      />
      <div className="flex flex-col gap-[18px]">
        <Moments load={load} typing={typing} locale={locale} messages={messages} />
        <Speed load={load} locale={locale} messages={messages} />
        <p className="m-0 mt-1.5 max-w-[760px] text-[clamp(16px,1.33vw,17px)] leading-relaxed text-slate">
          {emphasize(
            format(t.more, {
              cases: engineTests ? engineTests.cases.toLocaleString(locale) : t.casesPlaceholder,
              rss: load.rssMB.toLocaleString(locale),
            }),
          )}{" "}
          <a href={compatibilityListUrl} className="font-bold text-ink underline">
            {t.moreLink}
          </a>
        </p>
      </div>
    </Section>
  );
}
