import type { KeyStep } from "#models/AppReceives";

/** A stretch of the pinned scroll, in percent of its whole length. */
export interface Stretch {
  start: number;
  end: number;
}

/** Shares of one plain key: the empty field first, Space at the end, the finished word held after it. */
const lead = 0.4;
const space = 1.2;
const hold = 1;

/**
 * When each key is down while the reader scrolls the pinned comparison: one stretch per key, then
 * one for Space. A key that replaces letters lasts twice as long, so its answer can be read.
 */
export function keyStretches(steps: readonly KeyStep[]): Stretch[] {
  const shares = [...steps.map((step) => (step.kind === "replaced" ? 2 : 1)), space];
  const total = lead + shares.reduce((sum, share) => sum + share, 0) + hold;
  let reached = lead;
  return shares.map((share) => {
    const start = (reached / total) * 100;
    reached += share;
    return { start, end: (reached / total) * 100 };
  });
}

/** `stretch` cut at `share` of its length: what happens first, and what follows. */
export function cut({ start, end }: Stretch, share: number): [Stretch, Stretch] {
  const middle = start + (end - start) * share;
  return [
    { start, end: middle },
    { start: middle, end },
  ];
}

/** `stretch` as the `animation-range` of an element that follows the pinned scroll. */
export const rangeOf = ({ start, end }: Stretch) =>
  `contain ${start.toFixed(2)}% contain ${end.toFixed(2)}%`;
