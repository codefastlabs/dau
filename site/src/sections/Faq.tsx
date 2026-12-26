import type { ReactNode } from "react";
import { MacAlert, MacButton, MacIcon, MacStage, u } from "#components/MacMock";
import { Section, SectionHeading } from "#components/SectionHeading";
import { typingExample } from "#data/examples";
import { compatibilityCounts, verifiedMacOS } from "#data/site-data";
import { format } from "#i18n/locale";
import type { SectionProps } from "#sections/context";
import { emphasize } from "#sections/emphasize";

const markExample = typingExample("faq-vni-lan");
const digitExample = typingExample("faq-vni-double-digit");
const standaloneExample = typingExample("vni-standalone-digits");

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

/** The drawn "Allow “Dấu” to enable “Dấu”?" dialog with macOS's own body text and buttons. */
function PermissionDialog({ messages }: { messages: SectionProps["messages"]["faq"] }) {
  const t = messages.permissions;
  return (
    <MacStage label={t.dialogLabel} height={280}>
      <MacAlert
        icon={<MacIcon size={44} />}
        title={t.dialogTitle}
        titleFontSize={13}
        titleLineHeight={17}
        width={260}
        gap={7}
        padding={{ top: 16, x: 14, bottom: 14 }}
      >
        <span
          className="mb-2 text-center text-[#1d1d1f]"
          style={{ fontSize: u(11), lineHeight: u(14) }}
        >
          {t.dialogBody}
        </span>
        <div className="flex w-full" style={{ gap: u(8) }}>
          <MacButton height={26} fontSize={11} paddingX={10}>
            {t.dialogDeny}
          </MacButton>
          <MacButton primary highlighted height={26} fontSize={11} paddingX={10}>
            {t.dialogAllow}
          </MacButton>
        </div>
      </MacAlert>
    </MacStage>
  );
}

/** FAQ: nine questions, each a <details>. */
export function Faq({ messages }: SectionProps) {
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
              <PermissionDialog messages={t} />
            </div>
          </div>
        </Question>
        <Question question={t.builtIn.q}>
          <p className={answer}>
            {t.builtIn.aBefore}
            <a href="#why" className="font-bold text-ink underline">
              {t.builtIn.aLink}
            </a>
            {t.builtIn.aAfter}{" "}
            {format(t.builtIn.verified, {
              count: compatibilityCounts.verified,
              macOS: verifiedMacOS,
            })}
            <a href="#measured" className="font-bold text-ink underline">
              {messages.measured.title}
              {messages.measured.titleTail}
            </a>
          </p>
        </Question>
        <Question question={t.switching.q}>
          <p className={answer}>{t.switching.a}</p>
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
        <Question question={t.vni.q}>
          <p className={answer}>
            {format(t.vni.a, {
              markKeys: markExample.keys,
              mark: markExample.expected,
              digitKeys: digitExample.keys,
              digit: digitExample.expected,
              standalone: standaloneExample.expected,
            })}
          </p>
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
