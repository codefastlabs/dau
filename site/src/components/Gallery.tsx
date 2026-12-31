import { useEffect, useRef, useState, useSyncExternalStore, type ReactNode } from "react";

const noSubscription = () => () => {};

const pad = "max(24px, calc((100% - 1072px) / 2))";

function Chevron({ direction }: { direction: "left" | "right" }) {
  return (
    <svg
      width="18"
      height="18"
      viewBox="0 0 18 18"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d={direction === "left" ? "M11 3.5 5.5 9l5.5 5.5" : "M7 3.5 12.5 9 7 14.5"} />
    </svg>
  );
}

/**
 * One card of a gallery: a caption above a stage, both on the white of the card. On a low window
 * the stage is shorter, so the whole card and the controls below it fit under the navigation bar.
 */
export function GalleryCard({
  label,
  title,
  text,
  tall = false,
  heading: Heading = "h3",
  children,
}: {
  label: string;
  title: string;
  text: string;
  /** The stage is taller for the settings window. */
  tall?: boolean;
  /** One level below the title of the section the gallery is in. */
  heading?: "h2" | "h3";
  children: ReactNode;
}) {
  return (
    <li className="box-border flex shrink-0 grow-0 basis-[min(880px,calc(100%-48px))] snap-start flex-col overflow-hidden rounded-[28px] border border-ink/8 bg-card max-[720px]:basis-[calc(100%-48px)]">
      <div className="box-border flex h-[184px] flex-none flex-col gap-2.5 px-10 pt-8 pb-7 max-[720px]:h-auto max-[720px]:flex-auto max-[720px]:px-[22px] max-[720px]:pt-6 max-[720px]:pb-[22px]">
        <span className="text-sm font-bold text-ink-soft">{label}</span>
        <Heading className="m-0 text-[clamp(20px,1.9vw,24px)] leading-[1.2] font-extrabold tracking-[-0.4px] text-charcoal">
          {title}
        </Heading>
        <p className="m-0 max-w-[640px] text-[clamp(16px,1.33vw,17px)] leading-[1.55] text-slate">
          {text}
        </p>
      </div>
      <div
        className={`[container-type:size] relative flex flex-none items-center justify-center overflow-hidden [--stage-pad:64px] max-[720px]:h-[280px] max-[720px]:px-5 max-[720px]:[--stage-pad:0px] ${tall ? "h-[min(620px,max(360px,calc(100svh-384px)))]" : "h-[min(540px,max(360px,calc(100svh-384px)))]"}`}
      >
        {children}
      </div>
    </li>
  );
}

/**
 * A row of cards that scrolls sideways and snaps to one card at a time. The dots and the two
 * buttons need script, so they appear after hydration; without it the row still scrolls.
 */
export function Gallery({
  as: List = "ul",
  label,
  count,
  previousLabel,
  nextLabel,
  action,
  children,
}: {
  as?: "ul" | "ol";
  label: string;
  count: number;
  previousLabel: string;
  nextLabel: string;
  /** The download button, left of the controls on a desktop and below them on a phone. */
  action?: ReactNode;
  children: ReactNode;
}) {
  const list = useRef<HTMLUListElement & HTMLOListElement>(null);
  // False in the prerendered HTML and in the hydration render, true afterwards.
  const ready = useSyncExternalStore(
    noSubscription,
    () => true,
    () => false,
  );
  const [index, setIndex] = useState(0);

  useEffect(() => {
    const element = list.current;
    if (!element) return;
    let frame = 0;
    const update = () => {
      frame = 0;
      const cards = [...element.children] as HTMLElement[];
      const start = Number.parseFloat(getComputedStyle(element).paddingLeft);
      if (element.scrollLeft + element.clientWidth >= element.scrollWidth - 2) {
        setIndex(cards.length - 1);
        return;
      }
      const distance = (card: HTMLElement) =>
        Math.abs(card.offsetLeft - start - element.scrollLeft);
      const nearest = cards.reduce(
        (best, card, position) =>
          distance(card) < distance(cards[best] ?? card) ? position : best,
        0,
      );
      setIndex(nearest);
    };
    const onScroll = () => {
      if (frame === 0) frame = requestAnimationFrame(update);
    };
    update();
    element.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onScroll);
    return () => {
      element.removeEventListener("scroll", onScroll);
      window.removeEventListener("resize", onScroll);
      cancelAnimationFrame(frame);
    };
  }, []);

  const go = (target: number) => {
    const element = list.current;
    const card = element?.children[target] as HTMLElement | undefined;
    if (!element || !card) return;
    const start = Number.parseFloat(getComputedStyle(element).paddingLeft);
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    element.scrollTo({ left: card.offsetLeft - start, behavior: reduced ? "auto" : "smooth" });
  };

  return (
    <>
      <List
        ref={list}
        aria-label={label}
        className="relative m-0 mt-12 flex snap-x snap-mandatory [scrollbar-width:none] list-none gap-5 overflow-x-auto pb-1 max-[720px]:gap-3 [&::-webkit-scrollbar]:hidden"
        style={{ paddingInline: pad, scrollPaddingInline: pad }}
      >
        {children}
      </List>
      <div className="mx-auto mt-7 box-content flex max-w-[1072px] flex-wrap items-center justify-between gap-5 px-6 max-[720px]:mt-5 max-[720px]:flex-col max-[720px]:items-stretch">
        <div className="ml-auto flex min-h-11 items-center gap-4 max-[720px]:ml-0 max-[720px]:justify-between">
          {ready ? (
            <>
              <div
                aria-hidden="true"
                className="flex h-11 items-center gap-2.5 rounded-full bg-ink/8 px-[18px] max-[720px]:h-9 max-[720px]:gap-2 max-[720px]:px-3.5"
              >
                {Array.from({ length: count }, (_, position) => (
                  <i
                    // The dots never reorder; the position is the dot's identity.
                    // oxlint-disable-next-line react/no-array-index-key
                    key={position}
                    className={`block h-2 rounded-full ${position === index ? "w-7 bg-ink" : "w-2 bg-ink/30"}`}
                  />
                ))}
              </div>
              <div className="flex gap-3">
                {(
                  [
                    ["left", previousLabel, index === 0, index - 1],
                    ["right", nextLabel, index === count - 1, index + 1],
                  ] as const
                ).map(([direction, name, disabled, target]) => (
                  <button
                    key={direction}
                    type="button"
                    aria-label={name}
                    disabled={disabled}
                    onClick={() => go(target)}
                    className="inline-flex size-11 cursor-pointer items-center justify-center rounded-full border-0 bg-ink/8 p-0 text-ink disabled:cursor-default disabled:text-ink/30 max-[720px]:size-9"
                  >
                    <Chevron direction={direction} />
                  </button>
                ))}
              </div>
            </>
          ) : null}
        </div>
        {action ? (
          <div className="order-first flex flex-wrap items-center gap-x-5 gap-y-3 max-[720px]:order-none max-[720px]:flex-col max-[720px]:items-stretch max-[720px]:text-center">
            {action}
          </div>
        ) : null}
      </div>
    </>
  );
}
