import type { ReactNode } from "react";
import { MacStage } from "#components/MacMock";
import { PermissionDialog } from "#components/PermissionDialog";
import { Section, SectionHeading } from "#components/SectionHeading";
import { howItWorksPath } from "#data/site-data";
import { localizedPath } from "#i18n/locale";
import type { SectionProps } from "#sections/context";
import { emphasize } from "#sections/emphasize";

const answer = "m-0 mb-[22px] max-w-[760px] text-base leading-relaxed text-slate";

function Question({
  id,
  question,
  open = false,
  children,
}: {
  id?: string;
  question: string;
  open?: boolean;
  children: ReactNode;
}) {
  return (
    <details id={id} open={open} className="rounded-[20px] border border-ink/8 bg-card px-6">
      <summary className="flex min-h-16 items-center gap-4 text-lg font-bold text-charcoal max-sm:py-3.5">
        <span className="flex-1">{question}</span>
        <span
          aria-hidden="true"
          className="faq-toggle text-[26px] font-normal text-ink transition-transform duration-200"
        >
          +
        </span>
      </summary>
      {children}
    </details>
  );
}

/** FAQ: ten questions, each a <details>. */
export function Faq({ locale, messages }: SectionProps) {
  const t = messages.faq;
  return (
    <Section id="faq" className="bg-mist">
      <SectionHeading eyebrow={t.eyebrow} title={t.title} />
      <div data-reveal className="faq flex flex-col gap-3">
        <Question question={t.free.q} open>
          <p className={answer}>{t.free.a}</p>
        </Question>
        <Question question={t.data.q}>
          <p className={answer}>{t.data.a}</p>
        </Question>
        <Question question={t.permissions.q}>
          <div className="flex flex-col items-start gap-[18px] pb-[22px] min-[900px]:flex-row min-[900px]:gap-10 min-[900px]:pb-6">
            <p className="m-0 max-w-[520px] min-w-0 flex-1 text-[clamp(16px,1.33vw,17px)] leading-relaxed text-slate">
              {emphasize(t.permissions.a)}
            </p>
            <div className="@container w-full flex-none [--u:min(1px,100cqi_/_282)] min-[900px]:w-[420px]">
              <MacStage label={t.permissions.dialogLabel} height={280}>
                <PermissionDialog messages={messages} />
              </MacStage>
            </div>
          </div>
        </Question>
        <Question question={t.builtIn.q}>
          <p className={answer}>
            {t.builtIn.a}{" "}
            <a
              href={`${localizedPath(howItWorksPath, locale)}#why`}
              className="font-bold text-ink underline"
            >
              {t.builtIn.link}
            </a>
          </p>
        </Question>
        <Question question={t.switching.q}>
          <p className={answer}>{t.switching.a}</p>
        </Question>
        <Question question={t.otherSystems.q}>
          <p className={answer}>{t.otherSystems.a}</p>
        </Question>
        <Question question={t.sentenceCapitals.q}>
          <p className={answer}>{t.sentenceCapitals.a}</p>
        </Question>
        <Question question={t.skipped.q}>
          <p className={answer}>{t.skipped.intro}</p>
          <ul className="m-0 mb-[22px] max-w-[760px] pl-5 text-base leading-relaxed text-slate">
            {t.skipped.items.map((item) => (
              <li key={item.term} className="my-1">
                <b>{item.term}</b> {item.text}
              </li>
            ))}
          </ul>
        </Question>
        <Question question={t.cannotChoose.q}>
          <p className={answer}>{t.cannotChoose.a}</p>
        </Question>
        <Question id="uninstall" question={t.uninstall.q}>
          <p className={answer}>{t.uninstall.a}</p>
        </Question>
      </div>
    </Section>
  );
}
