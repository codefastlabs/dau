import type { ReactNode } from "react";
import type { Messages } from "#i18n/vi";

/** Columns of a strip: one per key, the last one wider when it holds the answer to the last key. */
const fourColumns = "grid-cols-[repeat(3,minmax(0,1fr))_minmax(0,1.7fr)]";
const fiveColumns = "grid-cols-5";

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

function KeyRow({ keys, columns }: { keys: readonly string[]; columns: string }) {
  return (
    <div className={`grid justify-items-center gap-1.5 ${columns}`} aria-hidden="true">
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
    <div className="flex min-h-14 items-center justify-center rounded-lg border border-ink/18 bg-white text-lg font-bold text-charcoal">
      {children}
    </div>
  );
}

/** Dark cell: text the app committed in one go. */
function Committed({ text, note }: { text: string; note: string }) {
  return (
    <div className="flex min-h-14 flex-col items-center justify-center gap-px rounded-lg bg-ink p-1 text-center text-lg font-bold text-paper">
      {text}
      <small className="text-xs leading-tight font-medium text-ink-pale/90">{note}</small>
    </div>
  );
}

/** A key the input method made up. */
function FakeKey({ children }: { children: string }) {
  return (
    <span className="inline-flex h-[26px] items-center justify-center rounded-[7px] border-[1.5px] border-dashed border-ink/60 bg-white px-2 text-[13px] font-semibold whitespace-nowrap text-charcoal">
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
  keyColumns: string;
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
        className="flex items-baseline justify-between gap-2 text-xs leading-snug text-muted"
        aria-hidden="true"
      >
        <b className="text-[13px] text-ink">{t.receivesTitle}</b>
        <span>{t.receivesAxis}</span>
      </div>
      <div aria-hidden="true" className="flex flex-col gap-2">
        {children}
        <Axis />
        <KeyRow keys={keys} columns={keyColumns} />
      </div>
    </div>
  );
}

interface ReceivesProps {
  messages: Messages;
  /** The keys of the example, last one included: the letters before it reach the app as typed. */
  keys: readonly string[];
  /** The word the last key produces. */
  word: string;
}

/** Built-in input: one underlined stretch of text from first to last key, committed at Space. */
export function BuiltInReceives({ messages, keys, word }: ReceivesProps) {
  const t = messages.why;
  return (
    <Strip
      messages={messages}
      label={t.builtInReceives}
      keys={[...keys, "Space"]}
      keyColumns={fiveColumns}
    >
      <div className={`grid items-stretch gap-1.5 ${fiveColumns}`}>
        <div className="col-[1/span_4] flex min-h-14 flex-col items-center justify-center gap-0.5 rounded-lg border-2 border-dashed border-ink bg-ink/5 text-center text-lg font-bold text-charcoal">
          <span className="underline decoration-2 underline-offset-[5px]">{word}</span>
          <small className="text-xs leading-tight font-medium text-iron">{t.builtInMarked}</small>
        </div>
        <Committed text={word} note={t.builtInCommitted} />
      </div>
    </Strip>
  );
}

/** Simulated keys: the letters, then at the last key a fake ⌫ and the text typed again. */
export function SimulatedReceives({ messages, keys }: ReceivesProps) {
  const t = messages.why;
  return (
    <Strip messages={messages} label={t.simulatedReceives} keys={keys} keyColumns={fourColumns}>
      <div className={`grid items-stretch gap-1.5 ${fourColumns}`}>
        {keys.slice(0, -1).map((key) => (
          <Letter key={key}>{key}</Letter>
        ))}
        <div className="flex flex-col items-center justify-center gap-0.5">
          <FakeKey>{t.simulatedFakeDelete}</FakeKey>
          <svg width="10" height="8" viewBox="0 0 10 8">
            <path d="M0 0 L10 0 L5 8 Z" className="fill-ink/70" />
          </svg>
          <FakeKey>{t.simulatedRetype}</FakeKey>
        </div>
      </div>
    </Strip>
  );
}

/** Dấu: the letters, then at the last key one in-place replacement. */
export function InPlaceReceives({ messages, keys, word }: ReceivesProps) {
  const t = messages.why;
  return (
    <Strip messages={messages} label={t.dauReceives} keys={keys} keyColumns={fourColumns}>
      <div className={`grid items-stretch gap-1.5 ${fourColumns}`}>
        {keys.slice(0, -1).map((key) => (
          <Letter key={key}>{key}</Letter>
        ))}
        <Committed text={word} note={t.dauInPlace} />
      </div>
    </Strip>
  );
}
