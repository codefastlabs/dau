import { useRef, type CSSProperties, type ReactNode } from "react";

/** How many times slower than typing the bar runs: slow enough to see Dấu finish first. */
export const slowness = 20;

function Key({ className, children }: { className: string; children: ReactNode }) {
  return (
    <span
      className={`${className} box-border inline-flex h-[38px] min-w-10 items-center justify-center rounded-[9px] border border-b-[3px] border-ink/20 bg-keycap px-3 text-[15px] font-bold text-charcoal`}
    >
      {children}
    </span>
  );
}

function Figure({ value, children }: { value: string; children: string }) {
  return (
    <>
      <span className="block text-[22px] font-extrabold text-ink">{value}</span>
      {children}
    </>
  );
}

/**
 * Dấu's slowest key drawn to scale inside the pause between two keys of a person typing fast. On
 * screen it runs once, `slowness` times slower than it happened (styles.css, "The pause between
 * two keys"); the button runs it again.
 */
export function SpeedBar({
  slowestMs,
  pauseMs,
  slowest,
  pause,
  labels,
}: {
  slowestMs: number;
  pauseMs: number;
  /** Both figures as the page writes them. */
  slowest: string;
  pause: string;
  labels: { drawing: string; slowest: string; pause: string; replay: string };
}) {
  const drawing = useRef<HTMLDivElement>(null);

  function replay() {
    const element = drawing.current;
    if (!element) return;
    element.removeAttribute("data-played");
    // Reading a size makes the browser drop the finished animations before they start again.
    void element.offsetWidth;
    element.setAttribute("data-played", "");
  }

  return (
    <div className="min-[900px]:col-start-2 min-[900px]:row-span-2 min-[900px]:row-start-1">
      <div
        ref={drawing}
        data-play
        // Drawn in markup, not a picture file, so it takes the image role with a label.
        // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
        role="img"
        aria-label={labels.drawing}
        className="speed-bar"
        style={
          {
            "--slowest": `${Math.round(slowestMs * slowness)}ms`,
            "--pause": `${Math.round(pauseMs * slowness)}ms`,
          } as CSSProperties
        }
      >
        <div className="mb-2.5 flex justify-between">
          <Key className="speed-first">j</Key>
          <Key className="speed-second">Space</Key>
        </div>
        <div className="relative h-10 overflow-hidden rounded-lg bg-ink-haze">
          <div className="speed-pause absolute inset-0 origin-left bg-ink-mist" />
          <div
            className="speed-slowest relative h-full origin-left rounded-r bg-ink"
            style={{ width: `${((slowestMs / pauseMs) * 100).toFixed(2)}%` }}
          />
        </div>
        <div className="mt-2.5 flex justify-between gap-5 text-[15px] leading-[1.4] text-slate">
          <span className="speed-done">
            <Figure value={slowest}>{labels.slowest}</Figure>
          </span>
          <span className="speed-next text-right">
            <Figure value={pause}>{labels.pause}</Figure>
          </span>
        </div>
      </div>
      <button
        type="button"
        onClick={replay}
        className="speed-replay mt-3.5 cursor-pointer items-center gap-1.5 rounded-full border-0 bg-ink/8 py-2 pr-3.5 pl-[11px] text-sm font-semibold text-ink transition-[scale] duration-150 active:scale-[0.97]"
      >
        <svg
          aria-hidden="true"
          width="16"
          height="16"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2.2"
          strokeLinecap="round"
          strokeLinejoin="round"
        >
          <path d="M4 12a8 8 0 1 0 2.6-5.9" />
          <path d="M4 4v4.5h4.5" />
        </svg>
        {labels.replay}
      </button>
    </div>
  );
}
