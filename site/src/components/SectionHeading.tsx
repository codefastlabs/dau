import type { ReactNode } from "react";

/** Eyebrow, title and lead that open a section. */
export function SectionHeading({
  eyebrow,
  title,
  titleTail,
  lead,
  leadWidth = "max-w-[760px]",
  balanced = false,
  onInk = false,
  opensPage = false,
}: {
  eyebrow: string;
  title: string;
  /** Second part of the title, in a lighter tone and the same size; starts with its space. */
  titleTail?: string;
  lead?: ReactNode;
  leadWidth?: string;
  /** Even title lines and no single word left on the lead's last line. */
  balanced?: boolean;
  onInk?: boolean;
  /** The section opens a page, so its title is the page's. */
  opensPage?: boolean;
}) {
  const Title = opensPage ? "h1" : "h2";
  return (
    <div data-reveal className="flex flex-col gap-3.5">
      <span
        className={`text-[13px] font-bold tracking-[1px] uppercase ${onInk ? "text-ink-pale" : "text-ink-soft"}`}
      >
        {eyebrow}
      </span>
      <Title
        className={`m-0 max-w-[940px] text-[clamp(32px,4.2vw,48px)] leading-[1.16] font-extrabold tracking-[-1px] ${balanced ? "text-balance" : ""} ${onInk ? "text-cream" : "text-charcoal"}`}
      >
        {title}
        {titleTail ? (
          <span className={onInk ? "text-ink-pale" : "text-title-tail"}>{titleTail}</span>
        ) : null}
      </Title>
      {lead ? (
        <p
          className={`m-0 text-[clamp(17px,1.5vw,19px)] leading-relaxed ${balanced ? "text-pretty" : ""} ${leadWidth} ${onInk ? "text-cream/85" : "text-slate"}`}
        >
          {lead}
        </p>
      ) : null}
    </div>
  );
}

/** Space above the first section of a page. */
export const pageTop = "pt-[clamp(40px,5vw,72px)]";

/** A full-width band holding one section in the page column. */
export function Section({
  id,
  className = "",
  opensPage = false,
  children,
}: {
  id: string;
  className?: string;
  /** The section follows the bar, so it needs less space above. */
  opensPage?: boolean;
  children: ReactNode;
}) {
  return (
    <section id={id} className={className}>
      <div
        className={`mx-auto box-content flex max-w-[1120px] flex-col gap-10 px-6 pb-[clamp(112px,11.25vw,144px)] ${opensPage ? pageTop : "pt-[clamp(112px,11.25vw,144px)]"}`}
      >
        {children}
      </div>
    </section>
  );
}
