import { Section, SectionHeading } from "#components/SectionHeading";
import { SeasonBand } from "#components/SeasonBand";
import { VietQRCard } from "#components/VietQRCard";
import { dayInVietnam, seasonOn, type Season } from "#data/season";
import { CodeIcon, FlagIcon, FlaskIcon, StarIcon } from "#components/Icons";
import { useSyncExternalStore, type ReactNode } from "react";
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

/** A card with a stroke icon; on phones the icon sits left of the title and text. */
function Way({ icon, title, text }: { icon: ReactNode; title: string; text: string }) {
  return (
    <li
      data-reveal
      className="grid min-w-0 grid-cols-[56px_minmax(0,1fr)] gap-x-4 gap-y-1.5 rounded-[20px] border border-ink/8 bg-card p-[22px] min-[641px]:flex min-[641px]:flex-col min-[641px]:gap-3.5 min-[641px]:rounded-3xl min-[641px]:p-7"
    >
      <span
        aria-hidden="true"
        className="row-span-2 flex size-14 items-center justify-center rounded-2xl bg-ink/8 p-[13px] text-ink min-[641px]:mb-1 min-[641px]:size-16 min-[641px]:rounded-[18px] min-[641px]:p-[15px]"
      >
        {icon}
      </span>
      <h2 className="m-0 text-[clamp(20px,1.9vw,24px)] leading-tight font-bold text-charcoal">
        {title}
      </h2>
      <p className="col-start-2 m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.6] text-slate min-[641px]:col-auto">
        {text}
      </p>
    </li>
  );
}

/**
 * Support page: ways to help, a thank-you to the person who makes Dấu (D39) with the Apple
 * account goal and the VietQR card, then thanks and money spent, each shown only once there is
 * a supporter who agreed to be named or an actual expense.
 */
export function Support({ locale, messages }: SectionProps) {
  const t = messages.support;
  const season = useSeason();
  const money = new Intl.NumberFormat(locale === "vi" ? "vi-VN" : "en-US", {
    style: "currency",
    currency: "VND",
  });
  return (
    <Section opensPage id="support">
      <SectionHeading
        opensPage
        eyebrow={t.eyebrow}
        title={t.title}
        titleTail={t.titleTail}
        lead={t.lead}
      />
      <div className="flex flex-col gap-4">
        <h2 className="m-0 text-[13px] font-bold text-ink-soft">{t.handTitle}</h2>
        <ul className="m-0 grid list-none grid-cols-1 gap-3.5 p-0 min-[641px]:grid-cols-2 min-[641px]:gap-5">
          <Way icon={<FlagIcon />} title={t.reportTitle} text={t.reportText} />
          <Way icon={<FlaskIcon />} title={t.betaTitle} text={t.betaText} />
          <Way icon={<CodeIcon />} title={t.codeTitle} text={t.codeText} />
          <Way icon={<StarIcon />} title={t.shareTitle} text={t.shareText} />
        </ul>
      </div>
      <div data-reveal className="overflow-hidden rounded-[28px] bg-navy">
        {season ? <SeasonBand season={season} messages={messages} /> : null}
        <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,400px),1fr))] items-start gap-9 p-[clamp(24px,4vw,44px)]">
          <div className="on-ink flex min-w-0 flex-col gap-5">
            <span className="text-[13px] font-bold text-ink-pale">{t.donateEyebrow}</span>
            <h2 className="m-0 text-[clamp(20px,1.9vw,24px)] leading-[1.25] font-extrabold text-cream">
              {t.donateTitle}
            </h2>
            <p className="m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.6] text-cream/88">
              {t.donateText}
            </p>
            <div className="flex flex-col gap-2.5 rounded-[18px] border border-cream/18 bg-cream/8 p-5">
              <div className="flex flex-wrap items-center justify-between gap-x-3 gap-y-2">
                <span className="text-[13px] font-bold text-ink-pale">{t.goalLabel}</span>
                <span className="box-content inline-flex h-7 items-center rounded-full border-[1.5px] border-cream/50 px-3 text-[13px] font-bold text-cream">
                  {appleDeveloperAccount.status === "funded"
                    ? t.goalFunded + formatDate(appleDeveloperAccount.registeredOn, locale)
                    : t.goalRaising}
                </span>
              </div>
              <h3 className="m-0 text-lg leading-[1.3] font-bold text-cream">{t.goalTitle}</h3>
              <p className="m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.55] text-cream/88">
                {t.goalText}
              </p>
            </div>
            {githubSponsors ? (
              <div className="flex flex-col gap-2.5 border-t border-cream/18 pt-5">
                <span className="text-[15px] font-bold text-cream">{t.abroadLabel}</span>
                <a
                  href={sponsorsUrl}
                  className="inline-flex min-h-12 items-center self-start rounded-full bg-cream px-[22px] py-3 text-[15px] font-bold text-navy no-underline"
                >
                  {t.sponsorsButton}
                </a>
                <span className="text-[13px] leading-normal text-cream/78">{t.sponsorsNote}</span>
              </div>
            ) : null}
          </div>
          <VietQRCard locale={locale} messages={messages} />
        </div>
      </div>
      {supporters.length > 0 ? (
        <div className="flex flex-col gap-5 rounded-[28px] border border-ink/8 bg-card p-[clamp(28px,4vw,48px)]">
          <h2 className="m-0 text-[clamp(20px,1.9vw,24px)] font-extrabold tracking-[-0.5px] text-ink">
            {t.thanksTitle}
          </h2>
          <p className="m-0 max-w-[760px] text-[clamp(16px,1.33vw,17px)] leading-[1.6] text-slate">
            {t.thanksText}
          </p>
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
          <p className="m-0 text-sm leading-[1.55] text-graphite">{t.consent}</p>
        </div>
      ) : null}
      {expenses.length > 0 ? (
        <div className="flex flex-col gap-3.5 border-t border-ink/12 pt-[18px]">
          <h2 className="m-0 text-[clamp(20px,1.9vw,24px)] font-bold text-charcoal">
            {t.expensesTitle}
          </h2>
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
                    <td className="border-t border-ink/10 py-3 pr-4 whitespace-nowrap">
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
        </div>
      ) : null}
    </Section>
  );
}
