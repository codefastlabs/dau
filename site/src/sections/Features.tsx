import type { ReactNode } from "react";
import { homePadding } from "#components/HomeHeading";
import { keyCaps, typingExample } from "#data/examples";
import type { SectionProps } from "#sections/context";

const addMarks = typingExample("day-add-marks-ca");
const config = typingExample("day-foreign-config");

const sample =
  "text-[clamp(32px,4.2vw,52px)] leading-tight font-bold tracking-[-1px] whitespace-nowrap";

function KeyCap({ children }: { children: ReactNode }) {
  return <span className="key-cap large">{children}</span>;
}

function Tile({
  title,
  titleTail,
  text,
  dark = false,
  children,
}: {
  title: string;
  titleTail: string;
  text: string;
  dark?: boolean;
  children: ReactNode;
}) {
  return (
    <article
      data-reveal
      className={`box-border flex min-w-0 flex-col gap-3.5 rounded-[32px] p-[clamp(28px,3.6vw,48px)] ${dark ? "bg-navy text-cream" : "bg-card text-charcoal"}`}
    >
      <h2 className="m-0 text-[clamp(23px,2.9vw,36px)] leading-[1.18] font-extrabold tracking-[-0.7px] text-balance">
        {title}
        <span className="block">{titleTail}</span>
      </h2>
      <p
        className={`m-0 text-[17px] leading-[1.55] text-pretty ${dark ? "text-cream/85" : "text-slate"}`}
      >
        {text}
      </p>
      <div className="mt-auto pt-[clamp(28px,4vw,56px)]">{children}</div>
    </article>
  );
}

/** Two things a reader's own input method may not do: marks added later (D20) and English (D4). */
export function Features({ messages }: SectionProps) {
  const t = messages.features;
  return (
    <section id="day">
      <div
        className={`mx-auto box-border grid max-w-[1168px] grid-cols-1 gap-5 min-[868px]:grid-cols-2 ${homePadding}`}
      >
        <Tile title={t.addMarksTitle} titleTail={t.addMarksTitleTail} text={t.addMarksText}>
          <div lang="vi" className={sample}>
            {t.addMarksContext}
            <span className="text-ink">{addMarks.expected}</span>
            <span className="mx-px inline-block h-[1em] w-[3px] bg-vermilion align-[-0.12em]" />
            {t.addMarksAfter}
          </div>
          <div className="mt-[18px] flex items-center gap-2.5 text-[15px] font-semibold text-slate">
            {t.addMarksHow}
            {keyCaps(addMarks).map((key) => (
              <KeyCap key={key}>{key}</KeyCap>
            ))}
          </div>
        </Tile>
        <Tile dark title={t.englishTitle} titleTail={t.englishTitleTail} text={t.englishText}>
          <div lang="vi" className={sample}>
            {t.englishContext}
            {config.expected.trim()}
          </div>
          <div aria-hidden="true" className="mt-[18px] flex flex-wrap gap-1.5">
            {[...config.keys.trim()].map((key) => (
              <KeyCap key={key}>{key}</KeyCap>
            ))}
          </div>
        </Tile>
      </div>
    </section>
  );
}
