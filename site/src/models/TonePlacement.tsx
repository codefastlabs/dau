import { keyCaps, typingExample, typingFrames } from "#data/examples";
import { format } from "#i18n/locale";
import type { Messages } from "#i18n/vi";
import { PauseButton } from "#components/PauseButton";
import { moments } from "#data/moment";
import { Frames, type FrameTiming } from "#models/Frames";

const timing: FrameTiming = { stepSeconds: 0.24, holdSeconds: 2.64 };

/**
 * One moment's animation: the whole sentence typed on one line from an empty field, the Space
 * between its two halves shown as a "Space" key. A mark is typed before the last letter of its
 * word where the sentence says so (D28).
 */
function sentence(moment: (typeof moments)[number]) {
  const example = typingExample(`hero-${moment}`);
  const textFrames = typingFrames(example);
  const keyFrames = ["", ...keyCaps(example)];
  if (textFrames.length !== keyFrames.length) {
    throw new Error(`Hero animation "${moment}": one text frame per key is required`);
  }
  return { example, textFrames, keyFrames };
}

const sentences = moments.map((moment) => ({ moment, ...sentence(moment) }));

/**
 * Hero animation: keys become marked text, showing only the key just typed (D28, D15). Every
 * moment's sentence is in the page; styles.css shows the one named by `data-moment` on <html>,
 * or "default" when no script has set it. The sentences sit in a grid with the pause button, so
 * the button stays a button, outside every element with the image role.
 */
export function TonePlacement({ messages }: { messages: Messages }) {
  return (
    <div className="box-border w-full overflow-hidden rounded-[22px] border border-ink/12 bg-window shadow-[0_30px_60px_-20px] shadow-shade/35">
      <div
        aria-hidden="true"
        className="box-content flex h-10 items-center gap-2 border-b border-hairline/6 bg-window-bar px-4"
      >
        <div className="flex gap-2">
          <span className="size-3 rounded-full bg-window-close" />
          <span className="size-3 rounded-full bg-window-minimize" />
          <span className="size-3 rounded-full bg-window-zoom" />
        </div>
        <span className="mr-[52px] flex-1 text-center text-xs text-muted">
          {messages.hero.windowTitle}
        </span>
        <svg width="22" height="16" viewBox="0 0 22 16" className="block flex-none">
          <path
            fillRule="evenodd"
            className="fill-charcoal"
            d="M4.5 0.5 H17.5 A4 4 0 0 1 21.5 4.5 V11.5 A4 4 0 0 1 17.5 15.5 H4.5 A4 4 0 0 1 0.5 11.5 V4.5 A4 4 0 0 1 4.5 0.5 Z M6.5 3.75 H8.3 L11 10.125 L13.7 3.75 H15.5 L11.9 12.25 H10.1 Z"
          />
        </svg>
      </div>
      <div className="grid grid-cols-[1fr_auto] items-start">
        {sentences.map(({ moment, example, textFrames, keyFrames }) => (
          <div key={moment} data-hero-moment={moment}>
            {/* The animation is markup, not a picture file, so it takes the image role with a
                label. The sentence wraps inside the field; 7.5cqi sizes it to the card, and a
                wide card has room for one line. */}
            <div
              // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
              role="img"
              aria-label={format(messages.hero.illustration, {
                keys: example.keys,
                text: example.expected,
              })}
              className="[container-type:inline-size] col-span-2 px-6 pt-[22px] min-[641px]:px-10 min-[641px]:pt-[30px]"
            >
              <div
                aria-hidden="true"
                className="relative h-[2.6em] text-[min(44px,7.5cqi)] leading-[1.25] font-semibold text-charcoal @min-[680px]:h-[1.3em]"
              >
                <Frames
                  timing={timing}
                  className="absolute inset-0 whitespace-pre-wrap"
                  frames={textFrames.map((text) => (
                    <>
                      {text}
                      <span className="hero-caret" />
                    </>
                  ))}
                />
              </div>
            </div>
            <div
              aria-hidden="true"
              className="my-[18px] ml-6 flex items-center gap-3.5 self-center min-[641px]:mt-[22px] min-[641px]:mb-6 min-[641px]:ml-10"
            >
              <span className="text-[13px] text-muted">{messages.hero.lastKey}</span>
              <span className="relative box-content inline-block size-14 rounded-xl border border-hairline/16 bg-keycap font-mono text-2xl font-semibold text-charcoal shadow-[0_3px_0] shadow-black/14">
                <Frames
                  timing={timing}
                  className="absolute inset-0 flex items-center justify-center"
                  frames={keyFrames.map((key, index) =>
                    key === "Space" ? (
                      // The frames never reorder; the index is the frame's identity.
                      // oxlint-disable-next-line react/no-array-index-key
                      <span key={index} className="text-[15px] font-semibold">
                        {key}
                      </span>
                    ) : (
                      key
                    ),
                  )}
                />
              </span>
            </div>
          </div>
        ))}
        <PauseButton messages={messages} className="mr-6 self-center min-[641px]:mr-10" />
      </div>
    </div>
  );
}
