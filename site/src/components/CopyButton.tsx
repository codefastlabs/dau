import { useEffect, useRef, useState, type ReactNode, type RefObject } from "react";
import { CheckIcon } from "#components/Icons";

const feedbackDuration = 2000;
const manualDuration = 5000;

/** What the button offers when the browser refuses to write to the clipboard. */
interface ManualCopy {
  /** The element holding the text; the button selects it so ⌘C copies it. */
  target: RefObject<HTMLElement | null>;
  label: string;
  /** Announced to screen readers once the text is selected. */
  message: string;
}

interface CopyButtonProps {
  text: string;
  /**
   * Shown beside a check mark once the text is on the clipboard. An empty label leaves the check
   * mark alone, so the button keeps the width of its own label. Without it the label stays and
   * the check mark follows it, which suits a link inside a sentence.
   */
  copiedLabel?: ReactNode;
  /** Announced to screen readers once the text is on the clipboard. */
  copiedMessage: string;
  /** Offered to the system share sheet first; the text is copied only when sharing is refused. */
  share?: ShareData;
  checkSize?: number;
  manual?: ManualCopy;
  className?: string;
  ariaLabel?: string;
  onCopied?: () => void;
  children: ReactNode;
}

type CopyState = "idle" | "copied" | "manual";

/**
 * Copies `text`, shows the result on the button for a moment and announces it in a polite live
 * region. The labels share one grid cell, so the button keeps the width of the widest.
 */
export function CopyButton({
  text,
  copiedLabel,
  copiedMessage,
  share,
  checkSize = 13,
  manual,
  className = "",
  ariaLabel,
  onCopied,
  children,
}: CopyButtonProps) {
  const [state, setState] = useState<CopyState>("idle");
  const [announcement, setAnnouncement] = useState("");
  const resetTimer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);

  useEffect(() => () => clearTimeout(resetTimer.current), []);

  function show(next: CopyState, message: string, duration: number) {
    clearTimeout(resetTimer.current);
    setState(next);
    // Clearing first makes a second copy announce again.
    setAnnouncement("");
    requestAnimationFrame(() => setAnnouncement(message));
    resetTimer.current = setTimeout(() => setState("idle"), duration);
  }

  /** True when the share sheet took over, whether or not the reader went on to send. */
  async function shared(): Promise<boolean> {
    if (!share || !navigator.share) return false;
    try {
      await navigator.share(share);
      return true;
    } catch (error) {
      return error instanceof DOMException && error.name === "AbortError";
    }
  }

  async function copy() {
    if (await shared()) return;
    try {
      await navigator.clipboard.writeText(text);
    } catch (error) {
      // The browser refused (no user activation, permission policy): select the text instead.
      if (!(error instanceof DOMException && error.name === "NotAllowedError")) throw error;
      const target = manual?.target.current;
      if (!manual || !target) return;
      const range = document.createRange();
      range.selectNodeContents(target);
      window.getSelection()?.removeAllRanges();
      window.getSelection()?.addRange(range);
      show("manual", manual.message, manualDuration);
      return;
    }
    show("copied", copiedMessage, feedbackDuration);
    onCopied?.();
  }

  const layer =
    "col-start-1 row-start-1 inline-flex items-center justify-center [gap:inherit] [text-decoration:inherit]";
  const visibleWhen = (shown: CopyState) => (state === shown ? "" : "invisible");

  return (
    <>
      <button
        type="button"
        className={`${className} transition-[background-color,scale] duration-150 active:scale-95 motion-reduce:transition-none motion-reduce:active:scale-100`}
        aria-label={ariaLabel}
        onClick={() => void copy()}
      >
        {copiedLabel === undefined ? (
          <>
            {children}
            {state === "copied" ? (
              <span className="ml-1 inline-block align-[-2px]">
                <CheckIcon size={checkSize} />
              </span>
            ) : null}
          </>
        ) : (
          <span className="inline-grid [gap:inherit] [text-decoration:inherit]">
            <span className={`${layer} ${visibleWhen("idle")}`}>{children}</span>
            <span className={`${layer} ${visibleWhen("copied")}`}>
              <CheckIcon size={checkSize} />
              {copiedLabel}
            </span>
            {manual ? (
              <span className={`${layer} ${visibleWhen("manual")}`}>{manual.label}</span>
            ) : null}
          </span>
        )}
      </button>
      <span aria-live="polite" className="sr-only">
        {announcement}
      </span>
    </>
  );
}
