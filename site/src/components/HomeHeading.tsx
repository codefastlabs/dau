/** Title of a home page section: one short claim, its second part in a lighter tone. */
export function HomeHeading({
  title,
  titleTail,
  className = "",
}: {
  title: string;
  /** Starts with its space, so the title reads as one sentence. */
  titleTail?: string;
  /** How the second part follows the first: on a line of its own by default. */
  className?: string;
}) {
  return (
    <h2
      className={`m-0 text-[clamp(31px,5vw,64px)] leading-[1.22] font-extrabold tracking-[-1.5px] text-balance text-charcoal ${className}`}
    >
      {title}
      {titleTail ? <span className="text-title-tail">{titleTail}</span> : null}
    </h2>
  );
}

/** Space above and below a home page section. */
export const homePadding = "px-6 py-[clamp(72px,9.4vw,120px)]";

/** The sentence under a home page title. */
export const homeLead =
  "m-0 max-w-[680px] text-[clamp(17px,1.6vw,20px)] leading-[1.6] text-balance text-slate";
