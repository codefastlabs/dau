import type { CSSProperties, ReactNode } from "react";
import { LandingLetter, markedLetter } from "#components/MarkedText";
import { keyCaps, typingExample, typingFrames } from "#data/examples";
import type { Messages } from "#i18n/vi";
import { columnsFor, keySteps, type KeyStep } from "#models/AppReceives";
import { cut, keyStretches, rangeOf, type Stretch } from "#models/scroll-schedule";

const viet = typingExample("three-ways-viet");
const keys = keyCaps(viet);
const texts = typingFrames(viet);
const steps = keySteps(texts);
const stretches = keyStretches(steps);
const spaceStretch = stretches.at(-1) ?? { start: 100, end: 100 };
const beforeKeys: Stretch = { start: 0, end: stretches[0]?.start ?? 0 };
const afterSpace: Stretch = { start: spaceStretch.start, end: 100 };
const columns = columnsFor(steps, true);

/** How far into a replacing key the fake ⌫ gives way to the retyped letters. */
const retypeAt = 0.45;
/** How long a cell takes to come in, and a mark to land, in percent of the scroll. */
const arrival = 3.3;
const landing = 5.4;

const during = (stretch: Stretch): CSSProperties => ({ animationRange: rangeOf(stretch) });
const from = (start: number, length = arrival) => during({ start, end: start + length });

/** One text the field shows during its stretch of the scroll. */
interface FieldText {
  stretch: Stretch;
  text: ReactNode;
  /** A key the input method makes up at this moment. */
  fake?: string;
}

const keyed = (index: number): Stretch => stretches[index] ?? beforeKeys;
const textAfter = (index: number) => texts[index + 1] ?? "";

/** A row's texts in order, from the empty field to the word with Space after it. */
function wholeRow(perKey: readonly FieldText[]): FieldText[] {
  return [
    { stretch: beforeKeys, text: "" },
    ...perKey,
    { stretch: afterSpace, text: `${viet.expected} ` },
  ];
}

const builtInTexts = wholeRow(
  steps.map((_, index) => ({
    stretch: keyed(index),
    text: <span className="underline decoration-2 underline-offset-[5px]">{textAfter(index)}</span>,
  })),
);

const simulatedTexts = (messages: Messages) =>
  wholeRow(
    steps.flatMap((step, index): FieldText[] => {
      if (step.kind === "typed") return [{ stretch: keyed(index), text: textAfter(index) }];
      const [erasing, retyping] = cut(keyed(index), retypeAt);
      return [
        { stretch: erasing, text: step.kept, fake: messages.why.simulatedFakeDelete },
        { stretch: retyping, text: textAfter(index), fake: messages.why.simulatedRetype },
      ];
    }),
  );

/** The replaced letters, highlighted, with the new mark landing on the letter it changes. */
function Replaced({ step, start }: { step: KeyStep & { kind: "replaced" }; start: number }) {
  const before = [...step.before];
  const range = {
    "--landing": rangeOf({ start, end: start + landing }),
    "--cooling": rangeOf({ start: start + landing, end: start + landing + arrival }),
  } as CSSProperties;
  return (
    <>
      {step.kept}
      <span className="rounded-md bg-ink-pale">
        {[...step.after].map((letter, index) => {
          const marked = markedLetter(letter, before[index]);
          return marked ? (
            <LandingLetter key={letter} letter={letter} marked={marked} style={range} />
          ) : (
            letter
          );
        })}
      </span>
    </>
  );
}

const dauTexts = wholeRow(
  steps.map((step, index) => ({
    stretch: keyed(index),
    text:
      step.kind === "replaced" ? (
        <Replaced step={step} start={keyed(index).start} />
      ) : (
        textAfter(index)
      ),
  })),
);

const dashed = "border-[1.5px] border-dashed border-ink/60";

function Field({ entries }: { entries: readonly FieldText[] }) {
  return (
    <div className="relative h-[42px] overflow-hidden rounded-xl border border-ink/14 text-2xl font-semibold text-charcoal min-[900px]:h-16 min-[900px]:text-[32px]">
      {entries.map(({ stretch, text, fake }, index) => (
        <span
          key={stretch.start}
          className={`ways-text absolute inset-y-0 left-3.5 flex items-center whitespace-pre ${index === 0 ? "first" : ""} ${index === entries.length - 1 ? "last" : ""}`}
          style={during(stretch)}
        >
          <span>{text}</span>
          <span className="ml-px h-6 w-0.5 bg-ink min-[900px]:h-8" />
          {fake ? (
            <span className={`ml-2 rounded-[7px] px-1.5 py-[3px] text-[13px] ${dashed}`}>
              {fake}
            </span>
          ) : null}
        </span>
      ))}
    </div>
  );
}

const cell =
  "ways-cell flex min-w-0 flex-col items-center justify-center rounded-[9px] text-base leading-[1.15] font-bold whitespace-nowrap";
const note = "text-xs font-medium";

function Letter({ index }: { index: number }) {
  return (
    <span
      className={`${cell} border border-ink/18 bg-card text-charcoal`}
      style={from(keyed(index).start)}
    >
      {keys[index]}
    </span>
  );
}

function Committed({ text, label, start }: { text: string; label: string; start: number }) {
  return (
    <span className={`${cell} bg-navy text-cream`} style={from(start)}>
      {text}
      <small className={note}>{label}</small>
    </span>
  );
}

function BuiltInCells({ messages }: { messages: Messages }) {
  const t = messages.why;
  const first = keyed(0).start;
  const last = keyed(steps.length - 1).start;
  return (
    <>
      <span
        className="ways-grow flex min-w-0 flex-col items-center justify-center rounded-[9px] border-2 border-dashed border-ink bg-ink/5 text-base leading-[1.15] font-bold whitespace-nowrap text-charcoal"
        style={{
          gridColumn: `1 / span ${steps.length}`,
          ...during({ start: first, end: last + arrival }),
        }}
      >
        <span className="ways-cell underline decoration-2" style={from(last)}>
          {viet.expected}
        </span>
        <small className={`ways-cell ${note}`} style={from(last + 1, arrival + 1)}>
          {t.builtInMarked}
        </small>
      </span>
      <Committed text={viet.expected} label={t.builtInCommitted} start={spaceStretch.start} />
    </>
  );
}

function SimulatedCells({ messages }: { messages: Messages }) {
  const t = messages.why;
  return steps.map((step, index) => {
    // Keys never reorder; the index is the key's identity.
    // oxlint-disable-next-line react/no-array-index-key
    if (step.kind === "typed") return <Letter key={index} index={index} />;
    const [erasing, retyping] = cut(keyed(index), retypeAt);
    const fake = `${cell} ${dashed} text-xs text-charcoal`;
    return (
      // oxlint-disable-next-line react/no-array-index-key
      <span key={index} className="grid gap-1">
        <span className={fake} style={from(erasing.start)}>
          {t.simulatedFakeDelete}
        </span>
        <span className={fake} style={from(retyping.start)}>
          {t.simulatedRetype}
        </span>
      </span>
    );
  });
}

function InPlaceCells({ messages }: { messages: Messages }) {
  return steps.map((step, index) =>
    step.kind === "typed" ? (
      // oxlint-disable-next-line react/no-array-index-key
      <Letter key={index} index={index} />
    ) : (
      <Committed
        // oxlint-disable-next-line react/no-array-index-key
        key={index}
        text={`${step.before}→${step.after}`}
        label={messages.why.dauInPlace}
        start={keyed(index).start}
      />
    ),
  );
}

const rowGrid =
  "grid grid-cols-1 items-center gap-1.5 min-[900px]:grid-cols-[minmax(0,1fr)_190px_minmax(0,1.25fr)] min-[900px]:gap-5";
const cellGrid = "grid h-12 gap-1 min-[900px]:h-16 min-[900px]:gap-1.5";

/** The name of a way, in two lines cut after its colon where it stands beside its field. */
function RowTitle({ children }: { children: string }) {
  const [name, ...rest] = children.split(/(?<=:) /);
  return (
    <span className="text-[15px] leading-[1.3] font-bold text-ink min-[900px]:text-[clamp(18px,1.9vw,23px)]">
      <span className="min-[900px]:block">{name} </span>
      {rest.join(" ")}
    </span>
  );
}

function Row({
  title,
  entries,
  emphasized = false,
  children,
}: {
  title: string;
  entries: readonly FieldText[];
  emphasized?: boolean;
  children: ReactNode;
}) {
  return (
    <div
      className={`${rowGrid} rounded-[18px] px-[11px] py-2.5 min-[900px]:h-[clamp(112px,20svh,158px)] min-[900px]:rounded-3xl min-[900px]:px-[22px] min-[900px]:py-4 ${emphasized ? "border-2 border-ink bg-emphasis" : "border border-ink/8 bg-card"}`}
    >
      <RowTitle>{title}</RowTitle>
      <Field entries={entries} />
      <div className={cellGrid} style={columns}>
        {children}
      </div>
    </div>
  );
}

/** The keys, once for all three rows: each cell below stands under the key that made it. */
function KeyRow() {
  return (
    <div className={`${rowGrid} px-3 min-[900px]:px-6`}>
      <div
        className="grid h-10 gap-1 min-[900px]:col-start-3 min-[900px]:h-12 min-[900px]:gap-1.5"
        style={columns}
      >
        {[...keys, "Space"].map((key, index) => {
          const stretch = keyed(index);
          const layer = "absolute -inset-px flex items-center justify-center rounded-[10px]";
          return (
            <span
              // oxlint-disable-next-line react/no-array-index-key
              key={index}
              className="ways-cap relative flex items-center justify-center rounded-[10px] border border-ink/18 bg-keycap text-sm font-bold text-charcoal shadow-[0_2px_0_color-mix(in_srgb,var(--color-ink)_18%,transparent)] min-[900px]:text-base"
              style={during(stretch)}
            >
              {key}
              <span
                className={`ways-pressed ${layer} bg-ink-mist text-ink`}
                style={during({ start: stretch.end, end: stretch.end + 1 })}
              >
                {key}
              </span>
              <span
                className={`ways-lit ${layer} bg-action text-on-action`}
                style={during(stretch)}
              >
                {key}
              </span>
            </span>
          );
        })}
      </div>
    </div>
  );
}

/** What each way does, in words, for the reader and for a screen reader. */
function Caption({ title, children }: { title: string; children: string }) {
  return (
    <div>
      <h3 className="m-0 mb-1.5 text-[clamp(18px,1.5vw,20px)] leading-[1.35] font-bold text-balance text-ink">
        {title}
      </h3>
      <p className="m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.55] text-pretty text-iron">
        {children}
      </p>
    </div>
  );
}

/**
 * The three ways as a scene that holds still while the reader's scroll presses the keys
 * (styles.css, "The scroll presses the keys"). Browsers that cannot tie an animation to the
 * scroll, and readers who ask for less motion, get ThreeWays instead.
 */
export function WaysByScroll({ messages }: { messages: Messages }) {
  const t = messages.why;
  return (
    <div className="ways-by-scroll flex-col gap-10">
      <div className="ways-track" aria-hidden="true">
        <div className="ways-stage flex flex-col justify-center gap-2 min-[900px]:gap-3">
          <KeyRow />
          <Row title={t.builtInTitle} entries={builtInTexts}>
            <BuiltInCells messages={messages} />
          </Row>
          <Row title={t.simulatedTitle} entries={simulatedTexts(messages)}>
            <SimulatedCells messages={messages} />
          </Row>
          <Row title={t.dauTitle} entries={dauTexts} emphasized>
            <InPlaceCells messages={messages} />
          </Row>
        </div>
      </div>
      <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,300px),1fr))] gap-7">
        <Caption title={t.builtInTitle}>{t.builtInCaption}</Caption>
        <Caption title={t.simulatedTitle}>{t.simulatedCaption}</Caption>
        <Caption title={t.dauTitle}>{t.dauCaption}</Caption>
      </div>
    </div>
  );
}
