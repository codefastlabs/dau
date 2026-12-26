import type { CSSProperties, ReactNode } from "react";
import type { Messages } from "#i18n/vi";

/** What one key does to the field: it appends its letter, or replaces the tail of the text. */
export type KeyStep =
  | { kind: "typed" }
  | {
      kind: "replaced";
      /** The text kept in front of the replaced letters. */
      kept: string;
      /** The letters replaced, and what they become. */
      before: string;
      after: string;
    };

/**
 * The step of each key, read from the field text before the first key and after each key. Like the
 * engine's diff (`VietEngine.diff`), only the shared start is kept: everything after it is
 * replaced, including letters that do not change.
 */
export function keySteps(frames: readonly string[]): KeyStep[] {
  return frames.slice(1).map((text, index): KeyStep => {
    const previous = frames[index] ?? "";
    if (text.startsWith(previous)) return { kind: "typed" };
    let kept = 0;
    while (text[kept] === previous[kept]) kept += 1;
    return {
      kind: "replaced",
      kept: text.slice(0, kept),
      before: previous.slice(kept),
      after: text.slice(kept),
    };
  });
}

/** Columns of a strip: one per key, wider where the key's answer needs room. */
export function columnsFor(steps: readonly KeyStep[], extraLast = false) {
  const columns: string[] = steps.map((step) =>
    step.kind === "replaced" ? "minmax(0,2.2fr)" : "minmax(0,1fr)",
  );
  if (extraLast) columns.push("minmax(0,2.4fr)");
  return { gridTemplateColumns: columns.join(" ") };
}

/** The time axis: the keys below it are typed left to right. */
function Axis() {
  return (
    <div className="relative mt-1.5 mr-2 mb-1 h-0.5 bg-ink/40" aria-hidden="true">
      <svg width="8" height="12" viewBox="0 0 8 12" className="absolute -top-[5px] -right-[3px]">
        <path d="M0 0 L8 6 L0 12 Z" className="fill-ink/70" />
      </svg>
    </div>
  );
}

function KeyRow({ keys, columns }: { keys: readonly string[]; columns: CSSProperties }) {
  return (
    <div className="grid justify-items-center gap-1.5" style={columns} aria-hidden="true">
      {keys.map((key, index) => (
        // Keys never reorder; the index is the key's identity.
        // oxlint-disable-next-line react/no-array-index-key
        <span key={index} className="key-cap h-6 min-w-6 rounded-md px-[5px] text-xs">
          {key}
        </span>
      ))}
    </div>
  );
}

/** A letter the app received on its own. */
function Letter({ children }: { children: string }) {
  return (
    <div className="flex min-h-14 items-center justify-center rounded-lg border border-ink/18 bg-card text-lg font-bold text-charcoal">
      {children}
    </div>
  );
}

/** Dark cell: text the app committed in one go. */
function Committed({ text, note }: { text: string; note: string }) {
  return (
    <div className="flex min-h-14 flex-col items-center justify-center gap-px rounded-lg bg-navy p-1 text-center text-lg font-bold text-cream">
      {text}
      <small className="text-xs leading-tight font-medium text-ink-pale/90">{note}</small>
    </div>
  );
}

/** A key the input method made up. */
function FakeKey({ children }: { children: string }) {
  return (
    <span className="box-content inline-flex h-[26px] items-center justify-center rounded-[7px] border-[1.5px] border-dashed border-ink/60 bg-card px-1.5 text-xs font-semibold whitespace-nowrap text-charcoal">
      {children}
    </span>
  );
}

function Strip({
  messages,
  label,
  keys,
  keyColumns,
  children,
}: {
  messages: Messages;
  label: string;
  keys: readonly string[];
  keyColumns: CSSProperties;
  children: ReactNode;
}) {
  const t = messages.why;
  return (
    <div
      // Drawn in markup, not a picture file, so it takes the image role with a label.
      // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
      role="img"
      aria-label={label}
      className="flex flex-col gap-2 rounded-[14px] bg-linen p-3"
    >
      <div
        className="flex items-baseline justify-between gap-2 text-xs leading-[1.3] text-muted"
        aria-hidden="true"
      >
        <b className="text-[13px] text-ink">{t.receivesTitle}</b>
        <span>{t.receivesAxis}</span>
      </div>
      {/* The row of what the app receives grows, so strips side by side end on the same axis. */}
      <div aria-hidden="true" className="flex flex-1 flex-col gap-2">
        <div className="grid flex-1">{children}</div>
        <Axis />
        <KeyRow keys={keys} columns={keyColumns} />
      </div>
    </div>
  );
}

interface ReceivesProps {
  messages: Messages;
  /** The key caps of the example. */
  keys: readonly string[];
  /** What each key does, from `keySteps`. */
  steps: readonly KeyStep[];
  /** The word the keys produce. */
  word: string;
}

/** Built-in input: one underlined stretch of text from first to last key, committed at Space. */
export function BuiltInReceives({ messages, keys, steps, word }: ReceivesProps) {
  const t = messages.why;
  const columns = columnsFor(steps, true);
  return (
    <Strip
      messages={messages}
      label={t.builtInReceives}
      keys={[...keys, "Space"]}
      keyColumns={columns}
    >
      <div className="grid items-stretch gap-1.5" style={columns}>
        <div
          className="flex min-h-14 flex-col items-center justify-center gap-0.5 rounded-lg border-2 border-dashed border-ink bg-ink/5 text-center text-lg font-bold text-charcoal"
          style={{ gridColumn: `1 / span ${steps.length}` }}
        >
          <span className="underline decoration-2 underline-offset-[5px]">{word}</span>
          <small className="text-xs leading-tight font-medium text-iron">{t.builtInMarked}</small>
        </div>
        <Committed text={word} note={t.builtInCommitted} />
      </div>
    </Strip>
  );
}

/** Simulated keys: each letter as typed, and where a key replaces letters, a fake ⌫ and the text typed again. */
export function SimulatedReceives({ messages, keys, steps }: ReceivesProps) {
  const t = messages.why;
  const columns = columnsFor(steps);
  return (
    <Strip messages={messages} label={t.simulatedReceives} keys={keys} keyColumns={columns}>
      <div className="grid items-stretch gap-1.5" style={columns}>
        {steps.map((step, index) =>
          step.kind === "typed" ? (
            // Keys never reorder; the index is the key's identity.
            // oxlint-disable-next-line react/no-array-index-key
            <Letter key={index}>{keys[index] ?? ""}</Letter>
          ) : (
            // oxlint-disable-next-line react/no-array-index-key
            <div key={index} className="flex flex-col items-center justify-center gap-0.5">
              <FakeKey>{t.simulatedFakeDelete}</FakeKey>
              <svg width="10" height="8" viewBox="0 0 10 8">
                <path d="M0 0 L10 0 L5 8 Z" className="fill-ink/70" />
              </svg>
              <FakeKey>{t.simulatedRetype}</FakeKey>
            </div>
          ),
        )}
      </div>
    </Strip>
  );
}

/** Dấu: each letter as typed, and where a key replaces letters, one in-place replacement. */
export function InPlaceReceives({ messages, keys, steps }: ReceivesProps) {
  const t = messages.why;
  const columns = columnsFor(steps);
  return (
    <Strip messages={messages} label={t.dauReceives} keys={keys} keyColumns={columns}>
      <div className="grid items-stretch gap-1.5" style={columns}>
        {steps.map((step, index) =>
          step.kind === "typed" ? (
            // oxlint-disable-next-line react/no-array-index-key
            <Letter key={index}>{keys[index] ?? ""}</Letter>
          ) : (
            // oxlint-disable-next-line react/no-array-index-key
            <Committed key={index} text={`${step.before}→${step.after}`} note={t.dauInPlace} />
          ),
        )}
      </div>
    </Strip>
  );
}
