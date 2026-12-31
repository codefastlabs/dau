import type { CSSProperties } from "react";
import { HomeHeading, homeLead, homePadding } from "#components/HomeHeading";
import { PauseButton } from "#components/PauseButton";
import { keyCaps, typingExample, typingFrames } from "#data/examples";
import type { SectionProps } from "#sections/context";

const word = typingExample("compare-dep");
const keys = keyCaps(word);
/** The field after each key; it never shows empty, so the two windows can be compared at any time. */
const frames = typingFrames(word).slice(1);

/** The last key before Space: what stands still without motion, as only there do the two differ. */
const restKey = keys.length - 2;

/** Seconds each key lasts; styles.css (`compare-shown`) shows a frame for one part in six of the cycle. */
const keySeconds = 1;

/** Starts part `index` of the loop at its own key; a negative delay leaves no empty first round. */
const atKey = (index: number): CSSProperties => ({
  animationDelay: `${(index - keys.length) * keySeconds}s`,
});

const rest = (index: number) => (index === restKey ? "rest" : "");

function ChromeWindow({
  context,
  underlined = false,
  title,
  text,
}: {
  context: string;
  underlined?: boolean;
  title: string;
  text: string;
}) {
  return (
    <figure className="m-0 flex min-w-0 flex-col gap-5">
      <div
        aria-hidden="true"
        className={`overflow-hidden rounded-[20px] border-2 bg-window ${underlined ? "border-ink/10" : "border-ink"}`}
      >
        <div className="flex h-11 items-center gap-2 bg-window-bar px-[18px]">
          <span className="size-3 flex-none rounded-full bg-window-close" />
          <span className="size-3 flex-none rounded-full bg-window-minimize" />
          <span className="size-3 flex-none rounded-full bg-window-zoom" />
          <span className="mr-[52px] flex-1 text-center text-[13px] font-medium text-muted">
            Google Chrome
          </span>
        </div>
        <div
          lang="vi"
          className="relative h-[clamp(150px,17vw,220px)] text-[clamp(25px,3.3vw,42px)] font-semibold tracking-[-0.5px]"
        >
          {frames.map((typed, index) => (
            <span
              key={typed}
              className={`compare-frame absolute inset-y-0 right-2 left-[clamp(20px,2.6vw,34px)] flex items-center whitespace-pre ${rest(index)}`}
              style={atKey(index)}
            >
              {context}
              {/* Space ends the word, and the underline with it. */}
              {underlined && !typed.endsWith(" ") ? (
                <span className="underline decoration-title-tail decoration-[3px] underline-offset-8">
                  {typed}
                </span>
              ) : (
                typed
              )}
              <span className="ml-[3px] inline-block h-[1.15em] w-[3px] bg-ink" />
            </span>
          ))}
        </div>
      </div>
      <figcaption className="flex flex-col gap-1.5">
        <strong className="text-[clamp(20px,1.9vw,24px)] leading-[1.35] font-bold text-ink">
          {title}
        </strong>
        <span className="text-[17px] leading-[1.6] text-slate">{text}</span>
      </figcaption>
    </figure>
  );
}

/** The one difference a reader can see: the same keys in Chrome, underlined and not (N3, D13). */
export function Compare({ messages }: SectionProps) {
  const t = messages.compare;
  return (
    <section id="compare" className="bg-mist">
      <div
        className={`mx-auto box-border flex max-w-[1168px] flex-col items-center gap-[clamp(32px,3.75vw,48px)] ${homePadding}`}
      >
        <div data-reveal className="flex flex-col items-center gap-5 text-center">
          <HomeHeading title={t.title} titleTail={t.titleTail} className="[&>span]:block" />
          <p className={homeLead}>{t.lead}</p>
        </div>
        <div
          // The caps are markup, not a picture file, so they take the image role with a label.
          // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
          role="img"
          aria-label={t.keysLabel}
          className="flex flex-wrap items-center justify-center gap-[clamp(5px,0.8vw,8px)]"
        >
          {keys.map((key, index) => (
            <span
              // Keys never reorder; the index is the key's identity.
              // oxlint-disable-next-line react/no-array-index-key
              key={index}
              className={`compare-key ${rest(index)}`}
              style={atKey(index)}
            >
              {key}
            </span>
          ))}
        </div>
        <div className="grid w-full grid-cols-1 gap-11 min-[868px]:grid-cols-2 min-[868px]:gap-6">
          <ChromeWindow
            underlined
            context={t.context}
            title={t.builtInTitle}
            text={t.builtInText}
          />
          <ChromeWindow context={t.context} title={t.dauTitle} text={t.dauText} />
        </div>
        <PauseButton messages={messages} />
      </div>
    </section>
  );
}
