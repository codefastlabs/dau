import type { CSSProperties, ReactNode } from "react";

export interface FrameTiming {
  /** How long each frame but the last stays on screen. */
  stepSeconds: number;
  /** How long the last frame stays before the animation starts over. */
  holdSeconds: number;
}

/**
 * The pace of the key-by-key models: 0.6 s a key is slow enough to follow each key and its
 * text, and the result stays 3 s (the last key lit for one step, then 2.4 s unlit).
 */
export const modelTiming: FrameTiming = { stepSeconds: 0.6, holdSeconds: 3 };

const ms = (seconds: number) => Math.round(seconds * 1000);

/** A short stable name for a block of CSS, so React writes each distinct block once. */
const cssName = (css: string) =>
  [...css].reduce((hash, char) => (hash * 33 + char.charCodeAt(0)) >>> 0, 5381).toString(36);

/** When each frame of an animation comes on screen, and how long the whole cycle lasts, in seconds. */
export interface FrameSchedule {
  starts: readonly number[];
  cycle: number;
}

/** One frame per step, the last held for `holdSeconds`. */
export const evenSchedule = (count: number, timing: FrameTiming): FrameSchedule => ({
  starts: Array.from({ length: count }, (_, index) => index * timing.stepSeconds),
  cycle: timing.stepSeconds * (count - 1) + timing.holdSeconds,
});

/**
 * Keyframes for a schedule: each frame is a copy of the same element, shown during its own
 * slice of the cycle by `animation-delay`, so the whole animation is CSS (docs/internal/Website.md).
 * A key cap lights up the same way, for the time its key lasts.
 */
function frameAnimation({ starts, cycle }: FrameSchedule) {
  const percent = (seconds: number) => ((seconds / cycle) * 100).toFixed(3);
  const duration = `${cycle.toFixed(2)}s step-end infinite`;
  /** An element shown from `start` for `seconds` in every cycle; its keyframes come with it. */
  const shown = (start: number, seconds: number) => {
    const name = `show-${ms(seconds)}-of-${ms(cycle)}`;
    return {
      name,
      css: `@keyframes ${name}{0%{opacity:1}${percent(seconds)}%{opacity:0}100%{opacity:0}}`,
      style: { animation: `${name} ${duration}`, animationDelay: `${start.toFixed(2)}s` },
    };
  };
  return {
    shown,
    frames: starts.map((start, index) => shown(start, (starts[index + 1] ?? cycle) - start)),
  };
}

/** The CSS of several shown elements, each distinct block once, and a stable name for it. */
function joinedCss(entries: readonly ({ css: string } | undefined)[]) {
  const css = [...new Set(entries.map((entry) => entry?.css).filter(Boolean))].join("");
  return { name: `frames-${cssName(css)}`, css };
}

interface FramesProps {
  frames: readonly ReactNode[];
  timing: FrameTiming;
  /** When each frame shows, in place of one frame per step of `timing`. */
  schedule?: FrameSchedule;
  /** Class of each frame element, next to `frame`. */
  className?: string;
  style?: CSSProperties;
}

/** Frames of one animation, stacked in place; reduced motion shows only the last. */
export function Frames({ frames, timing, schedule, className = "", style }: FramesProps) {
  const shown = frameAnimation(schedule ?? evenSchedule(frames.length, timing)).frames;
  const { name, css } = joinedCss(shown);
  return (
    <>
      <style href={name} precedence="default">
        {css}
      </style>
      {frames.map((content, index) => {
        const last = index === frames.length - 1;
        return (
          <span
            // Frames never reorder; the index is the frame's identity.
            // oxlint-disable-next-line react/no-array-index-key
            key={index}
            className={`frame ${last ? "last" : ""} ${className}`}
            style={{ ...style, ...shown[index]?.style }}
          >
            {content}
          </span>
        );
      })}
    </>
  );
}

/** One frame of a typing field: the text, then the caret, then an optional note after it. */
export type FieldFrame = ReactNode | { text: ReactNode; afterCaret: ReactNode };

function isNoted(frame: FieldFrame): frame is { text: ReactNode; afterCaret: ReactNode } {
  return typeof frame === "object" && frame !== null && "afterCaret" in frame;
}

/** A text field that replays typed frames, each with a caret after the text. */
export function TypingField({
  frames,
  timing = modelTiming,
  schedule,
  small = false,
  code = false,
}: {
  frames: readonly FieldFrame[];
  timing?: FrameTiming;
  schedule?: FrameSchedule;
  small?: boolean;
  /** A code editor line: Ink field, Giấy monospace text. */
  code?: boolean;
}) {
  return (
    <div
      className={`typing-field ${small ? "small" : ""} ${code ? "code" : ""}`}
      aria-hidden="true"
    >
      <Frames
        timing={timing}
        schedule={schedule}
        frames={frames.map((frame) => (
          <>
            {isNoted(frame) ? frame.text : frame}
            <span className="caret" />
            {isNoted(frame) ? frame.afterCaret : null}
          </>
        ))}
      />
    </div>
  );
}

/**
 * A row of key caps above a typing field. The field starts on `frames[0]` (empty, or the word
 * already in the document) for one step, shows the text after each key while that key lights
 * up, then holds the result, which is all reduced motion shows. `keyForFrame[i]` is the key whose
 * press shows frame `i` (-1 for the starting frame); by default frame `i` comes from key `i - 1`.
 */
export function TypingDemo({
  keys,
  frames,
  keyForFrame = frames.map((_, index) => index - 1),
  keySteps,
  cycleSeconds,
  small = false,
  code = false,
  timing = modelTiming,
}: {
  keys: readonly ReactNode[];
  frames: readonly FieldFrame[];
  keyForFrame?: readonly number[];
  /** Steps each key lasts, its frames sharing them evenly; by default one step a frame. */
  keySteps?: readonly number[];
  /** The whole cycle, so demos side by side light the same key at once; by default the result holds `holdSeconds`. */
  cycleSeconds?: number;
  small?: boolean;
  code?: boolean;
  timing?: FrameTiming;
}) {
  if (keyForFrame.length !== frames.length) throw new Error("TypingDemo: one key index per frame");
  const step = timing.stepSeconds;
  const framesOf = (key: number) => keyForFrame.filter((index) => index === key).length;
  const slots = keys.map((_, key) => keySteps?.[key] ?? framesOf(key));
  const slotStart = slots.map(
    (_, key) => step * (1 + slots.slice(0, key).reduce((sum, steps) => sum + steps, 0)),
  );
  const starts = keyForFrame.map((key, index) => {
    if (key < 0) return 0;
    const nth = keyForFrame.slice(0, index).filter((other) => other === key).length;
    return (slotStart[key] ?? 0) + (nth * (slots[key] ?? 0) * step) / framesOf(key);
  });
  const cycle = cycleSeconds ?? (starts.at(-1) ?? 0) + timing.holdSeconds;
  const animation = frameAnimation({ starts, cycle });
  const lit = keys.map((_, key) =>
    framesOf(key) === 0
      ? undefined
      : animation.shown(slotStart[key] ?? 0, (slots[key] ?? 0) * step),
  );
  const { name, css } = joinedCss(lit);
  return (
    <>
      <style href={name} precedence="default">
        {css}
      </style>
      <div className="flex flex-wrap items-center gap-1.5" aria-hidden="true">
        {keys.map((key, index) => (
          // Keys never reorder; the index is the key's identity.
          // oxlint-disable-next-line react/no-array-index-key
          <span key={index} className="key-cap relative">
            {key}
            <span className="key-lit" style={lit[index]?.style}>
              {key}
            </span>
          </span>
        ))}
      </div>
      <TypingField
        frames={frames}
        timing={timing}
        schedule={{ starts, cycle }}
        small={small}
        code={code}
      />
    </>
  );
}
