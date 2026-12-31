import { Section, SectionHeading } from "#components/SectionHeading";
import { FactRow, icons, Privacy as PrivacyModel } from "#models/Privacy";
import type { SectionProps } from "#sections/context";

/** Privacy, on Ink: the two parts of Dấu, open source, and how the page counts (D8, N2, D45). */
export function Privacy({ messages }: SectionProps) {
  const t = messages.privacy;
  return (
    <Section opensPage id="privacy-detail" className="bg-navy">
      <SectionHeading
        opensPage
        eyebrow={t.eyebrow}
        title={t.title}
        titleTail={t.titleTail}
        lead={t.lead}
        onInk
      />
      <PrivacyModel messages={messages} />
      <div className="grid grid-cols-1 gap-3 min-[900px]:grid-cols-2 min-[900px]:gap-12">
        <FactRow icon={icons.source}>
          <b>{t.sourceLead}</b>
          {t.sourceText}
        </FactRow>
        <FactRow icon={icons.viewsOnly}>
          <b>{t.countsLead}</b>
          {t.countsText}
        </FactRow>
      </div>
    </Section>
  );
}
