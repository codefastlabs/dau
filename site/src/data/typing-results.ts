// The results of the full typing run, as the moments a reader knows (docs/internal/Website.md, "Kiểm thử").
// Pure functions, so tests can feed them results.

import momentsFile from "#data/typing-moments.json" with { type: "json" };

/** Where one case was typed, by the app names of scripts/selftest/typing/run.sh. */
export interface CaseResult {
  right: string[];
  wrong: string[];
}

/** Results by case id of scripts/selftest/typing/regression-cases.tsv. */
export type CaseResults = Record<string, CaseResult>;

/** A moment in which text easily breaks, and the cases that type through it. */
export interface TypingMoment {
  id: string;
  cases: readonly string[];
  /** Part of what the cases type. */
  sample: string;
}

export interface MomentResult extends TypingMoment {
  /** Every place the moment was typed in, in the order of the run. */
  places: { app: string; right: boolean }[];
}

export const typingMoments: readonly TypingMoment[] = momentsFile;

/** How the text typed under heavy load opens (scripts/selftest/load/run.sh, --text std). */
export const busySample = "Chiều nay anh có rảnh không";

/** The places of a run, each once, in the order they were typed in. */
export function typedPlaces(results: CaseResults): string[] {
  return [...new Set(Object.values(results).flatMap(({ right, wrong }) => [...right, ...wrong]))];
}

/**
 * The moments with their places. A place is right when it was right in every case of the moment
 * typed there. A moment none of whose cases the run typed is left out: a release shows only what
 * was typed on it.
 */
export function momentResults(
  results: CaseResults,
  moments: readonly TypingMoment[] = typingMoments,
): MomentResult[] {
  const order = typedPlaces(results);
  return moments.flatMap((moment) => {
    const typed = moment.cases.flatMap((id) => results[id] ?? []);
    const places = order
      .filter((app) => typed.some(({ right, wrong }) => right.includes(app) || wrong.includes(app)))
      .map((app) => ({ app, right: !typed.some(({ wrong }) => wrong.includes(app)) }));
    return places.length > 0 ? [{ ...moment, places }] : [];
  });
}
