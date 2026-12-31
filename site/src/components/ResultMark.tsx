import type { ReactNode } from "react";

/** What a typing test found: right, right with underlining, right in some places, or no test yet. */
export type Result = "right" | "underline" | "partly" | "untested";

/** The results are told apart by their sign, never by hue alone. */
const signs: Record<Result, ReactNode> = {
  right: (
    <>
      <circle cx="10" cy="10" r="10" className="fill-ink" />
      <path d="M5.8 10.4l2.9 2.9 5.6-6" className="stroke-cream" strokeWidth="2" />
    </>
  ),
  underline: (
    <>
      <circle cx="10" cy="10" r="10" className="fill-ink-pale" />
      <path d="M7 5v4.2a3 3 0 0 0 6 0V5M6 15h8" className="stroke-ink" strokeWidth="1.8" />
    </>
  ),
  untested: (
    <>
      <circle
        cx="10"
        cy="10"
        r="9"
        className="stroke-title-tail"
        strokeWidth="1.6"
        strokeDasharray="3 2.6"
      />
      <path d="M6.5 10h7" className="stroke-title-tail" strokeWidth="1.8" />
    </>
  ),
  partly: (
    <>
      <circle cx="10" cy="10" r="9" className="fill-card stroke-ink" strokeWidth="2" />
      <path d="M10 5.4v5.4M10 14.2v.1" className="stroke-ink" strokeWidth="2.2" />
    </>
  ),
};

/** The sign of a result, for the eye only: the words beside it say the same. */
export function ResultMark({ result, className }: { result: Result; className: string }) {
  return (
    <svg
      aria-hidden="true"
      width="20"
      height="20"
      viewBox="0 0 20 20"
      fill="none"
      strokeLinecap="round"
      strokeLinejoin="round"
      className={`flex-none ${className}`}
    >
      {signs[result]}
    </svg>
  );
}
