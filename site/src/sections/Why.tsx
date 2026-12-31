import { PauseButton } from "#components/PauseButton";
import { Section, SectionHeading } from "#components/SectionHeading";
import { ThreeWays } from "#models/ThreeWays";
import { WaysByScroll } from "#models/WaysByScroll";
import type { SectionProps } from "#sections/context";

/** How it works: three kinds of input methods on the same keys (N3, D13). */
export function Why({ messages }: SectionProps) {
  const t = messages.why;
  return (
    <Section opensPage id="why" className="bg-mist">
      <SectionHeading
        opensPage
        balanced
        eyebrow={t.eyebrow}
        title={t.title}
        titleTail={t.titleTail}
        lead={t.lead}
      />
      <WaysByScroll messages={messages} />
      <div className="ways-in-cards grid grid-cols-[repeat(auto-fit,minmax(min(100%,300px),1fr))] items-stretch gap-5">
        <ThreeWays messages={messages} />
        <div className="col-[1/-1] -my-3 flex justify-end">
          <PauseButton messages={messages} />
        </div>
      </div>
    </Section>
  );
}
