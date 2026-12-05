import { usePaused, togglePaused } from "#components/motion";
import type { Messages } from "#i18n/vi";

/**
 * Round button that pauses or resumes every looping animation of the page (WCAG 2.2.2); the
 * label says what a press does. Hidden when the reader asks for reduced motion.
 */
export function PauseButton({
  messages,
  className = "",
}: {
  messages: Messages;
  className?: string;
}) {
  const paused = usePaused();
  return (
    <button
      type="button"
      aria-label={paused ? messages.motion.play : messages.motion.pause}
      onClick={togglePaused}
      className={`motion-toggle inline-flex size-11 flex-none cursor-pointer items-center justify-center border-0 bg-transparent p-0 ${className}`}
    >
      <span className="inline-flex size-9 items-center justify-center rounded-full bg-ink/8">
        <svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true">
          {paused ? (
            <path
              d="M3 1.5 L10.5 6 L3 10.5 Z"
              className="fill-ink stroke-ink"
              strokeWidth="1"
              strokeLinejoin="round"
            />
          ) : (
            <>
              <rect x="2" y="1" width="3" height="10" rx="1" className="fill-ink" />
              <rect x="7" y="1" width="3" height="10" rx="1" className="fill-ink" />
            </>
          )}
        </svg>
      </span>
    </button>
  );
}
