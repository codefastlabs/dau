import { useRef } from "react";
import { track } from "#analytics/tracking";
import { AppIcon } from "#components/AppIcon";
import { CopyButton } from "#components/CopyButton";
import { DownloadButton } from "#components/DownloadButton";
import { DownloadIcon, LinkIcon } from "#components/Icons";
import { press } from "#components/press";
import { SectionHeading } from "#components/SectionHeading";
import { SendToMacButton } from "#components/SendToMacButton";
import { checksum, downloadUrl, homebrewCask, offeredBuild } from "#data/site-data";
import { format } from "#i18n/locale";
import { homebrewCommand, releasesUrl } from "#links";
import type { SectionProps } from "#sections/context";
import { formatDate, formatMegabytes } from "#sections/formatting";

/**
 * Download: the offered build from the appcast, its checksum, Homebrew once the cask exists (D6).
 * A phone gets the button that sends the page to a Mac first, another computer the link to copy
 * (docs/internal/Website.md).
 */
export function Download(props: SectionProps) {
  const { locale, messages, pageUrl } = props;
  const t = messages.download;
  const homebrewCode = useRef<HTMLElement>(null);
  const checksumCode = useRef<HTMLElement>(null);
  const manualLabels = {
    label: messages.copyButton.manual,
    message: messages.copyButton.manualMessage,
  };
  const version = offeredBuild?.shortVersion ?? t.versionPlaceholder;
  const date = offeredBuild?.pubDate ? formatDate(offeredBuild.pubDate, locale) : t.datePlaceholder;
  const size = offeredBuild?.lengthBytes
    ? format(t.sizeValue, { size: formatMegabytes(offeredBuild.lengthBytes, locale) })
    : t.sizePlaceholder;
  // The .dmg keeps its release asset name, so the command names the file the browser saved.
  const checksumCommand = `shasum -a 256 ~/Downloads/${
    offeredBuild ? downloadUrl.slice(downloadUrl.lastIndexOf("/") + 1) : t.fileNamePlaceholder
  }`;
  const beta = offeredBuild?.betaNumber;
  return (
    <section id="download">
      <div className="mx-auto box-content flex max-w-[1120px] flex-col gap-10 px-6 py-[clamp(112px,11.25vw,144px)]">
        <SectionHeading eyebrow={t.eyebrow} title={t.title} titleTail={t.titleTail} />
        <div
          data-reveal
          className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,320px),1fr))] items-center gap-10 rounded-[32px] border border-ink/10 bg-card p-[clamp(20px,5vw,56px)]"
        >
          <div className="col-[1/-1] hidden flex-col gap-3 phone:flex">
            <SendToMacButton
              messages={messages}
              pageUrl={pageUrl}
              className="box-border inline-flex h-14 items-center justify-center gap-2.5 rounded-full border-0 bg-action px-7 text-lg font-bold text-on-action"
            />
            <span className="text-[15px] leading-normal text-pretty text-slate">
              {messages.sendToMac.note}
            </span>
          </div>
          <div className="col-[1/-1] hidden flex-col items-start gap-3 rounded-2xl bg-mist p-4 other-computer:flex">
            <span className="text-[15px] leading-normal font-semibold text-charcoal">
              {messages.copyLink.macOnly}
            </span>
            <CopyButton
              text={pageUrl}
              copiedLabel={messages.copyLink.copied}
              copiedMessage={messages.copyLink.copied}
              checkSize={18}
              className="box-border inline-flex cursor-pointer items-center gap-2.5 rounded-full border-0 bg-action px-6 py-[13px] text-base font-bold text-on-action"
            >
              <LinkIcon />
              {messages.copyLink.label}
            </CopyButton>
          </div>
          <div className="flex min-w-0 flex-col gap-[18px]">
            <div className="flex items-center gap-4">
              <AppIcon size={72} marksLand />
              <div className="flex flex-col gap-0.5">
                <span className="text-3xl font-extrabold text-charcoal">
                  {beta === undefined
                    ? format(t.name, { version })
                    : format(t.nameBeta, { version, beta })}
                </span>
                <span className="text-sm text-muted">{format(t.released, { size, date })}</span>
              </div>
            </div>
            <span className="text-[15px] leading-relaxed text-slate">{t.requirements}</span>
            {beta === undefined ? null : (
              <span className="text-[15px] leading-relaxed font-semibold text-charcoal">
                {t.beta}
              </span>
            )}
            <div className="flex flex-wrap gap-3">
              <span className="contents non-mac:hidden">
                <DownloadButton
                  {...props}
                  className="box-border inline-flex items-center gap-2.5 rounded-full bg-action px-7 py-[15px] text-base font-bold text-on-action no-underline"
                >
                  {t.dmg}
                </DownloadButton>
              </span>
              {/* On another computer the file itself, to carry to a Mac. */}
              <a
                href={downloadUrl}
                onClick={() => track("download_click", { locale })}
                className={`hidden items-center gap-2.5 rounded-full bg-ink/8 px-6 py-[15px] text-base font-semibold text-ink no-underline other-computer:inline-flex ${press}`}
              >
                <DownloadIcon />
                {t.dmg}
              </a>
              <a
                href={releasesUrl}
                className={`inline-flex items-center rounded-full bg-ink/8 px-6 py-[15px] text-base font-semibold text-ink no-underline ${press}`}
              >
                {t.history}
              </a>
            </div>
          </div>
          <div className="flex min-w-0 flex-col gap-3.5">
            {homebrewCask ? (
              <div id="homebrew" className="flex flex-col gap-3.5">
                <span className="text-sm font-bold text-charcoal">{t.homebrewTitle}</span>
                <div className="flex items-center rounded-2xl bg-than py-3.5 pr-3.5 pl-5">
                  <code
                    ref={homebrewCode}
                    className="command-line flex-auto py-[5px] font-mono text-[13px] leading-normal text-cream [--fade:16px]"
                  >
                    {homebrewCommand}
                  </code>
                  <CopyButton
                    text={homebrewCommand}
                    copiedLabel={messages.copyButton.copied}
                    copiedMessage={t.homebrewCopied}
                    manual={{ target: homebrewCode, ...manualLabels }}
                    ariaLabel={t.homebrewCopyLabel}
                    onCopied={() => track("homebrew_copy", { locale })}
                    className="box-border inline-flex h-[34px] flex-none cursor-pointer items-center gap-[5px] rounded-full border-0 bg-cream/14 px-3.5 text-sm font-semibold text-cream hover:bg-cream/22"
                  >
                    {t.homebrewCopy}
                  </CopyButton>
                </div>
              </div>
            ) : null}
            <div className="flex min-w-0 flex-col gap-1">
              <span className="text-xs font-semibold tracking-[0.3px] text-muted">
                {t.checksumLabel}
              </span>
              <code className="max-w-[32ch] font-mono text-xs leading-normal wrap-anywhere text-slate">
                {checksum ?? t.checksumPlaceholder}
              </code>
            </div>
            <div className="flex flex-col gap-1 border-t border-ink/10 pt-3.5">
              <span className="text-sm font-bold text-charcoal">{t.verifiableTitle}</span>
              <span className="text-sm leading-normal text-slate">{t.verifiableText}</span>
              <div className="mt-1.5 box-border inline-flex max-w-full items-center self-start rounded-full bg-ink/6 py-[3px] pr-[3px] pl-3">
                <code
                  ref={checksumCode}
                  className="command-line font-mono text-[13px] leading-normal text-ink"
                >
                  {checksumCommand}
                </code>
                <CopyButton
                  text={checksumCommand}
                  copiedLabel=""
                  copiedMessage={t.checksumCopied}
                  manual={{ target: checksumCode, ...manualLabels }}
                  ariaLabel={t.checksumCopyLabel}
                  className="box-border inline-flex h-[26px] flex-none cursor-pointer items-center gap-[5px] rounded-full border-0 bg-ink/10 px-[11px] text-[13px] font-semibold text-ink hover:bg-ink/16"
                >
                  {t.homebrewCopy}
                </CopyButton>
              </div>
            </div>
            <div className="rounded-2xl bg-mist px-4 py-3.5 text-sm leading-normal text-slate non-mac:hidden">
              {t.otherDeviceBefore}
              <CopyButton
                text={pageUrl}
                copiedMessage={messages.copyLink.copied}
                checkSize={14}
                className="cursor-pointer border-0 bg-transparent p-0 font-bold text-ink underline"
              >
                {t.otherDeviceLink}
              </CopyButton>
              {t.otherDeviceAfter}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
