import type { ReactNode } from "react";
import { AppIcon } from "#components/AppIcon";
import { MacAlert, MacBar, MacButton, MacStage } from "#components/MacMock";
import { Section, SectionHeading } from "#components/SectionHeading";
import { typingExample } from "#data/examples";
import { verifiedApps, verifiedMacOS } from "#data/site-data";
import { format, joinList } from "#i18n/locale";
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
    <details id={id} open={open} className="rounded-[20px] border border-ink/8 bg-white px-6">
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

/** The drawn "Allow “Dấu” to enable “Dấu”?" dialog; its body lines and the other button are bars. */
function PermissionDialog({ messages }: { messages: SectionProps["messages"]["faq"] }) {
  const t = messages.permissions;
  return (
    <MacStage label={t.dialogLabel} className="h-[280px]">
      <MacAlert
        icon={<AppIcon size={44} />}
        title={t.dialogTitle}
        titleClassName="text-[13px] leading-[17px]"
        width={250}
        className="gap-[7px] px-4 pt-4 pb-3.5"
      >
        <MacBar width={196} />
        <span className="mb-2 block">
          <MacBar width={150} />
        </span>
        <div className="flex w-full gap-2">
          <MacButton height={26}>
            <MacBar width={54} dark />
          </MacButton>
          <MacButton primary highlighted height={26} className="text-xs">
            {t.dialogAllow}
          </MacButton>
        </div>
      </MacAlert>
    </MacStage>
  );
}

/** 8. FAQ: nine questions, each a <details>. */
export function Faq({ locale, messages }: SectionProps) {
  const t = messages.faq;
  const verified = format(t.builtIn.verified, {
    count: verifiedApps(locale).length,
    apps: joinList(verifiedApps(locale), locale),
    macOS: verifiedMacOS,
  });
  return (
    <Section id="faq" className="bg-mist">
      <SectionHeading eyebrow={t.eyebrow} title={t.title} />
      <div className="faq flex flex-col gap-3">
        <Question question={t.free.q} open>
          <p className={answer}>{t.free.a}</p>
        </Question>
        <Question question={t.data.q}>
          <p className={answer}>{t.data.a}</p>
        </Question>
        <Question question={t.permissions.q}>
          <div className="flex flex-col items-start gap-[18px] pb-[22px] min-[900px]:flex-row min-[900px]:gap-10 min-[900px]:pb-6">
            <p className="m-0 max-w-[520px] min-w-0 flex-1 text-base leading-relaxed text-slate">
              {emphasize(t.permissions.a)}
            </p>
            <div className="w-full flex-none min-[900px]:w-[420px]">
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
            {t.builtIn.aAfter} {verified}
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
