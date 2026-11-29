import { Section, SectionHeading } from "#components/SectionHeading";
import { SeasonBand } from "#components/SeasonBand";
import { VietQRCard } from "#components/VietQRCard";
import { dayInVietnam, seasonOn, type Season } from "#data/season";
import { useSyncExternalStore } from "react";
import { appleDeveloperAccount, expenses, githubSponsors, supporters } from "#data/site-data";
import { sponsorsUrl } from "#links";
import type { SectionProps } from "#sections/context";
import { formatDate } from "#sections/formatting";

/** The theme for today in Vietnam, chosen in the browser: the prerendered page has none. */
function useSeason(): Season | undefined {
  return useSyncExternalStore(
    () => () => {},
    () => seasonOn(dayInVietnam(new Date())),
    () => undefined,
  );
}

const symbol =
  "flex size-9 flex-none items-center justify-center rounded-[10px] bg-ink/8 text-lg text-ink";

function Way({ mark, title, text }: { mark: string; title: string; text: string }) {
  return (
    <div className="flex items-start gap-3.5 border-t border-ink/10 py-4">
      <span aria-hidden="true" className={symbol}>
        {mark}
      </span>
      <div className="flex min-w-0 flex-col gap-1">
        <h3 className="m-0 text-lg font-bold text-charcoal">{title}</h3>
        <p className="m-0 text-[15px] leading-[1.55] text-slate">{text}</p>
      </div>
    </div>
  );
}

/**
 * 10. Contribute: ways to help, a thank-you to the person who makes Dấu (D39) with the Apple
 * account goal and the VietQR card, thanks with the supporters who agreed to be named, and
 * only money actually spent.
 */
export function Contribute({ locale, messages }: SectionProps) {
  const t = messages.contribute;
  const season = useSeason();
  const money = new Intl.NumberFormat(locale === "vi" ? "vi-VN" : "en-US", {
    style: "currency",
    currency: "VND",
  });
  return (
    <Section id="contribute">
      <SectionHeading eyebrow={t.eyebrow} title={t.title} lead={t.lead} />
      <div className="flex flex-col">
        <span className="pb-1.5 text-[13px] font-bold text-ink-soft">{t.handTitle}</span>
        <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,460px),1fr))] gap-x-8">
          <Way mark="!" title={t.reportTitle} text={t.reportText} />
          <Way mark="β" title={t.betaTitle} text={t.betaText} />
          <Way mark="{ }" title={t.codeTitle} text={t.codeText} />
          <Way mark="♥" title={t.shareTitle} text={t.shareText} />
        </div>
      </div>
      <div className="overflow-hidden rounded-[28px] bg-ink">
        {season ? <SeasonBand season={season} messages={messages} /> : null}
        <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,400px),1fr))] items-start gap-9 p-[clamp(24px,4vw,44px)]">
          <div className="on-ink flex min-w-0 flex-col gap-5">
            <span className="text-[13px] font-bold text-ink-pale">{t.donateEyebrow}</span>
            <h3 className="m-0 text-[clamp(26px,3vw,34px)] leading-[1.15] font-extrabold text-paper">
              {t.donateTitle}
            </h3>
            <p className="m-0 text-base leading-[1.6] text-paper/88">{t.donateText}</p>
            <p className="m-0 text-base leading-[1.6] font-bold text-paper">{t.donateFree}</p>
            <div className="flex flex-col gap-2.5 rounded-[18px] border border-paper/18 bg-paper/8 p-5">
              <div className="flex flex-wrap items-center justify-between gap-x-3 gap-y-2">
                <span className="text-[13px] font-bold text-ink-pale">{t.goalLabel}</span>
                <span className="inline-flex h-7 items-center rounded-full border-[1.5px] border-paper/50 px-3 text-[13px] font-bold text-paper">
                  {appleDeveloperAccount.status === "funded"
                    ? t.goalFunded + formatDate(appleDeveloperAccount.registeredOn, locale)
                    : t.goalRaising}
                </span>
              </div>
              <h4 className="m-0 text-lg leading-[1.3] font-bold text-paper">{t.goalTitle}</h4>
              <p className="m-0 text-[15px] leading-[1.55] text-paper/88">{t.goalText}</p>
              <p className="m-0 text-[13px] leading-normal text-paper/72">{t.goalNote}</p>
            </div>
            {githubSponsors ? (
              <div className="flex flex-col gap-2.5 border-t border-paper/18 pt-5">
                <span className="text-[15px] font-bold text-paper">{t.abroadLabel}</span>
                <a
                  href={sponsorsUrl}
                  className="inline-flex min-h-12 items-center self-start rounded-full bg-paper px-[22px] py-3 text-[15px] font-bold text-ink no-underline"
                >
                  {t.sponsorsButton}
                </a>
                <span className="text-[13px] leading-normal text-paper/78">{t.sponsorsNote}</span>
              </div>
            ) : null}
          </div>
          <VietQRCard locale={locale} messages={messages} />
        </div>
      </div>
      <div className="flex flex-col gap-5 rounded-[28px] border border-ink/8 bg-white p-[clamp(28px,4vw,48px)]">
        <h3 className="m-0 text-[clamp(28px,3.4vw,36px)] font-extrabold tracking-[-0.5px] text-ink">
          {t.thanksTitle}
        </h3>
        <p className="m-0 max-w-[760px] text-[17px] leading-[1.6] text-slate">{t.thanksText}</p>
        {supporters.length > 0 ? (
          <ul aria-label={t.supportersLabel} className="m-0 flex list-none flex-wrap gap-2.5 p-0">
            {supporters.map((supporter) => (
              <li
                key={supporter.name}
                className="inline-flex h-11 items-center rounded-full border border-ink/14 bg-paper px-5 text-[17px] font-bold text-ink"
              >
                {supporter.name}
              </li>
            ))}
          </ul>
        ) : null}
        <p className="m-0 text-base leading-[1.6] font-semibold text-ink">{t.invite}</p>
        <p className="m-0 text-sm leading-[1.55] text-graphite">{t.consent}</p>
      </div>
      <div className="flex flex-col gap-3.5 border-t border-ink/12 pt-[18px]">
        <h3 className="m-0 text-xl font-bold text-charcoal">{t.expensesTitle}</h3>
        <p className="m-0 text-base leading-relaxed text-slate">{t.expensesText}</p>
        {expenses.length > 0 ? (
          <div className="overflow-x-auto">
            <table className="w-full border-collapse text-[15px] text-charcoal">
              <thead>
                <tr>
                  <th
                    scope="col"
                    className="pr-4 pb-2 text-left text-[13px] font-semibold text-graphite"
                  >
                    {t.expensesDate}
                  </th>
                  <th
                    scope="col"
                    className="pr-4 pb-2 text-left text-[13px] font-semibold text-graphite"
                  >
                    {t.expensesItem}
                  </th>
                  <th
                    scope="col"
                    className="pb-2 text-right text-[13px] font-semibold text-graphite"
                  >
                    {t.expensesAmount}
                  </th>
                </tr>
              </thead>
              <tbody>
                {expenses.map((expense) => (
                  <tr key={`${expense.date}-${expense.item.en}`}>
                    <td className="border-t border-ink/10 py-3 pr-4">
                      {formatDate(expense.date, locale)}
                    </td>
                    <td className="border-t border-ink/10 py-3 pr-4">{expense.item[locale]}</td>
                    <td className="border-t border-ink/10 py-3 text-right whitespace-nowrap">
                      {expense.currency === "VND"
                        ? money.format(expense.amount)
                        : `${expense.amount.toLocaleString(locale)} ${expense.currency}`}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <p className="m-0 text-base leading-relaxed text-slate">{t.expensesEmpty}</p>
        )}
      </div>
    </Section>
  );
}
