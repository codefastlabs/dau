import { track } from "#analytics/tracking";
import { CopyButton } from "#components/CopyButton";
import { DownloadButton } from "#components/DownloadButton";
import { DownloadIcon } from "#components/Icons";
import { useRef } from "react";
import { compatibilityCounts, downloadUrl, homebrewCask, offeredBuild } from "#data/site-data";
import { format } from "#i18n/locale";
import { homebrewCommand, repositoryUrl } from "#links";
import { TonePlacement } from "#models/TonePlacement";
import type { SectionProps } from "#sections/context";
import { formatMegabytes } from "#sections/formatting";

/** 2. Hero: the one idea of the page, the main buttons and the typing animation. */
export function Hero({ locale, messages, pageUrl }: SectionProps) {
  const t = messages.hero;
  const d = messages.download;
  const homebrewCode = useRef<HTMLElement>(null);
  const requirements = format(t.requirements, {
    version: offeredBuild?.shortVersion ?? d.versionPlaceholder,
    size: offeredBuild?.lengthBytes
      ? format(d.sizeValue, { size: formatMegabytes(offeredBuild.lengthBytes, locale) })
      : d.sizePlaceholder,
  });
  return (
    <section id="top">
      <div className="mx-auto box-border grid max-w-[1168px] grid-cols-1 items-center gap-14 px-6 pt-12 pb-24 min-[901px]:min-h-[calc(80svh-73px)] min-[901px]:content-center min-[901px]:gap-16 min-[901px]:pt-[88px] min-[901px]:pb-28">
        <div className="flex min-w-0 flex-col gap-6 min-[901px]:items-center min-[901px]:text-center">
          <span className="text-[13px] font-bold tracking-[1px] text-ink-soft uppercase">
            {t.eyebrow}
            <span className="max-[640px]:hidden">{t.eyebrowSuffix}</span>
          </span>
          <h1 className="m-0 max-w-[1120px] text-[clamp(36px,5.6vw,72px)] leading-[1.04] font-extrabold tracking-[-2px] text-balance text-charcoal">
            {t.title} <br className="max-[900px]:hidden" />
            {t.titleSecond}
          </h1>
          <p className="m-0 max-w-[560px] text-[clamp(17px,1.5vw,19px)] leading-[1.55] text-pretty text-slate min-[901px]:max-w-[680px]">
            {format(t.subtitle, { count: compatibilityCounts.verified })}
          </p>
          <div className="flex flex-col gap-3 min-[901px]:items-center">
            <div className="flex flex-wrap gap-3 min-[901px]:justify-center">
              <DownloadButton
                href={downloadUrl}
                onClick={() => track("download_click", { locale })}
                withIcon
                className="box-border inline-flex items-center gap-2.5 rounded-full border-0 bg-action px-7 py-[15px] text-base font-bold text-on-action no-underline"
                copyLabel={messages.copyLink.label}
                copiedMessage={messages.copyLink.copied}
                pageUrl={pageUrl}
              >
                <DownloadIcon />
                {t.download}
              </DownloadButton>
              <a
                href={repositoryUrl}
                className="inline-flex items-center rounded-full bg-ink/8 px-6 py-[15px] text-base font-semibold text-ink no-underline"
              >
                {t.source}
              </a>
            </div>
            <span className="hidden text-[15px] leading-normal text-slate non-mac:block">
              {messages.copyLink.macOnly}
            </span>
          </div>
          <div className="flex flex-col gap-1.5 min-[901px]:items-center">
            <span className="text-sm text-muted">{requirements}</span>
            {homebrewCask ? (
              <div className="mt-1 box-border inline-flex max-w-full items-center self-start rounded-full bg-ink/6 py-[3px] pr-[3px] pl-3 non-mac:hidden">
                <code
                  ref={homebrewCode}
                  className="command-line font-mono text-[13px] leading-normal text-ink"
                >
                  {homebrewCommand}
                </code>
                <CopyButton
                  text={homebrewCommand}
                  copiedLabel={messages.copyButton.copied}
                  copiedMessage={d.homebrewCopied}
                  manual={{
                    target: homebrewCode,
                    label: messages.copyButton.manual,
                    message: messages.copyButton.manualMessage,
                  }}
                  ariaLabel={d.homebrewCopyLabel}
                  onCopied={() => track("homebrew_copy", { locale })}
                  className="box-border inline-flex h-[26px] flex-none cursor-pointer items-center gap-[5px] rounded-full border-0 bg-ink/10 px-[11px] text-[13px] font-semibold text-ink hover:bg-ink/16"
                >
                  {d.homebrewCopy}
                </CopyButton>
              </div>
            ) : null}
          </div>
        </div>
        <div className="flex min-w-0 justify-center [&>div]:max-w-[880px]">
          <TonePlacement messages={messages} />
        </div>
      </div>
    </section>
  );
}
