import type { CSSProperties, ReactNode } from "react";

/** Where marks sit around the letter they land on; styles.css cuts them out of the whole letter by it. */
export type MarkPlace = "above" | "below" | "around" | "horn" | "horn-below" | "bar";

export interface MarkedLetter {
  /** The letter before the marks land. */
  base: string;
  place: MarkPlace;
}

const dotBelow = "\u0323";
const horn = "\u031b";

/** The letter without any mark: "e" for "ệ", "d" for "đ". */
export const bareLetter = (letter: string) =>
  (letter.normalize("NFD")[0] ?? letter).replace("đ", "d").replace("Đ", "D");

/** The marks that turn `base` into `letter`, or undefined when nothing lands on it. */
export function markedLetter(letter: string, base = bareLetter(letter)): MarkedLetter | undefined {
  if (letter === base) return undefined;
  if (bareLetter(letter) !== letter.normalize("NFD")[0]) return { base, place: "bar" };
  const already = new Set(base.normalize("NFD"));
  const marks = [...letter.normalize("NFD")].slice(1).filter((mark) => !already.has(mark));
  const below = marks.includes(dotBelow);
  if (marks.includes(horn)) return { base, place: below ? "horn-below" : "horn" };
  if (!below) return { base, place: "above" };
  return { base, place: marks.length > 1 ? "around" : "below" };
}

/** How many letters of `text` have marks, so the text after it can continue their order. */
export const countMarks = (text: string) =>
  [...text.normalize("NFC")].filter((letter) => markedLetter(letter)).length;

/** One letter drawn as `marked.base` with its marks landing on it; the letter itself stays in the text. */
export function LandingLetter({
  letter,
  marked,
  style,
}: {
  letter: string;
  marked: MarkedLetter;
  style?: CSSProperties;
}) {
  const { base, place } = marked;
  return (
    <span
      className="marked"
      data-base={base}
      data-letter={letter}
      data-marks={place}
      data-tall={base === base.toUpperCase() || undefined}
      style={style}
    >
      {letter}
    </span>
  );
}

/**
 * Text whose marks land one after another on the bare letters, inside an element of class
 * `marks-land` (styles.css). `from` is how many marks landed before it.
 */
export function MarkedText({ text, from = 0 }: { text: string; from?: number }) {
  const pieces: ReactNode[] = [];
  let plain = "";
  let order = from;
  for (const letter of text.normalize("NFC")) {
    const marked = markedLetter(letter);
    if (!marked) {
      plain += letter;
      continue;
    }
    pieces.push(
      plain,
      <LandingLetter
        key={order}
        letter={letter}
        marked={marked}
        style={{ "--order": order } as CSSProperties}
      />,
    );
    plain = "";
    order += 1;
  }
  return (
    <>
      {pieces}
      {plain}
    </>
  );
}
