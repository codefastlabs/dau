import { useEffect, useRef } from "react";
import { track } from "#analytics/tracking";
import { AppIcon } from "#components/AppIcon";
import { CopyButton } from "#components/CopyButton";
import { DownloadButton } from "#components/DownloadButton";
import { HomeHeading, homePadding } from "#components/HomeHeading";
import { DownloadIcon } from "#components/Icons";
import { press } from "#components/press";
import { checksum, downloadUrl, homebrewCask, offeredBuild } from "#data/site-data";
import { format } from "#i18n/locale";
import { homebrewCommand } from "#links";
import type { SectionProps } from "#sections/context";
import { formatMegabytes } from "#sections/formatting";

const note = "m-0 hidden text-[17px] leading-normal text-pretty text-slate";
const heading = "m-0 text-[15px] font-bold text-charcoal";
const commandRow = "flex items-center rounded-[14px] bg-card py-2 pr-2 pl-[18px]";
const command = "command-line flex-auto font-mono text-sm leading-normal text-charcoal";
const copy =
  "box-border inline-flex h-9 flex-none cursor-pointer items-center gap-[5px] rounded-full border-0 bg-ink/8 px-3.5 text-sm font-semibold text-ink hover:bg-ink/14";

/** Opens the other ways to install for a link to the Homebrew command inside them. */
function useOpenAtHomebrew() {
  const details = useRef<HTMLDetailsElement>(null);
  useEffect(() => {
    const open = () => {
      if (window.location.hash !== "#homebrew" || !details.current) return;
      details.current.open = true;
      document.getElementById("homebrew")?.scrollIntoView();
    };
    open();
    window.addEventListener("hashchange", open);
    return () => window.removeEventListener("hashchange", open);
  }, []);
  return details;
}

/**
 * Download: the offered build from the appcast, then Homebrew once the cask exists (D6) and the
 * checksum. A phone gets the button that sends the page to a Mac, another computer the link to
 * copy and the file itself (docs/internal/Website.md, "Tải về").
 */
export function Download(props: SectionProps) {
  const { locale, messages } = props;
  const t = messages.download;
  const details = useOpenAtHomebrew();
  const homebrewCode = useRef<HTMLElement>(null);
  const checksumCode = useRef<HTMLElement>(null);
  const manualLabels = {
    label: messages.copyButton.manual,
    message: messages.copyButton.manualMessage,
  };
  const size = offeredBuild?.lengthBytes
    ? format(t.sizeValue, { size: formatMegabytes(offeredBuild.lengthBytes, locale) })
    : t.sizePlaceholder;
  const beta = offeredBuild?.betaNumber;
  // The .dmg keeps its release asset name, so the command names the file the browser saved.
  const checksumCommand = `shasum -a 256 ~/Downloads/${
    offeredBuild ? downloadUrl.slice(downloadUrl.lastIndexOf("/") + 1) : t.fileNamePlaceholder
  }`;
  return (
    <section id="download">
      <div
        className={`mx-auto box-border flex max-w-[768px] flex-col items-center gap-[26px] text-center ${homePadding}`}
      >
        <div data-reveal className="flex flex-col items-center gap-[26px]">
          <AppIcon size={112} marksLand />
          <HomeHeading title={t.title} titleTail={t.titleTail} />
        </div>
        <DownloadButton
          {...props}
          className="box-border inline-flex min-h-16 items-center justify-center gap-3 rounded-full border-0 bg-action px-10 text-xl font-bold text-on-action no-underline"
        >
          {t.dmg}
        </DownloadButton>
        <p className={`${note} phone:block`}>{messages.sendToMac.note}</p>
        <p className={`${note} other-computer:block`}>{messages.copyLink.macOnly}</p>
        {/* On another computer the file itself, to carry to a Mac. */}
        <a
          href={downloadUrl}
          onClick={() => track("download_click", { locale })}
          className={`hidden min-h-12 items-center gap-2.5 rounded-full bg-ink/8 px-6 text-base font-semibold text-ink no-underline other-computer:inline-flex ${press}`}
        >
          <DownloadIcon />
          {t.dmg}
        </a>
        <p className="m-0 text-[17px] leading-relaxed text-balance text-slate">
          {format(t.requirements, { size })}
          <br />
          {beta === undefined
            ? format(t.stable, { version: offeredBuild?.shortVersion ?? t.versionPlaceholder })
            : format(t.beta, { beta })}
        </p>
        <details ref={details} className="other-ways w-full">
          <summary className="inline-flex min-h-11 cursor-pointer items-center gap-2 text-base font-bold text-ink">
            {t.otherWays}
            <svg
              width="14"
              height="14"
              viewBox="0 0 14 14"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <path d="M3 5l4 4 4-4" />
            </svg>
          </summary>
          <div className="flex flex-col gap-3.5 pt-3.5 text-left text-[15px] leading-[1.55] text-slate">
            {homebrewCask ? (
              <div id="homebrew" className="flex flex-col gap-3.5">
                <h3 className={heading}>{t.homebrewTitle}</h3>
                <div className={commandRow}>
                  <code ref={homebrewCode} className={command}>
                    {homebrewCommand}
                  </code>
                  <CopyButton
                    text={homebrewCommand}
                    copiedLabel={messages.copyButton.copied}
                    copiedMessage={t.homebrewCopied}
                    manual={{ target: homebrewCode, ...manualLabels }}
                    ariaLabel={t.homebrewCopyLabel}
                    onCopied={() => track("homebrew_copy", { locale })}
                    className={copy}
                  >
                    {t.homebrewCopy}
                  </CopyButton>
                </div>
              </div>
            ) : null}
            <h3 className={heading}>{t.checksumLabel}</h3>
            <code className="block rounded-[14px] bg-card px-[18px] py-3.5 font-mono text-sm leading-[1.55] wrap-anywhere text-charcoal">
              {checksum ?? t.checksumPlaceholder}
            </code>
            <p className="m-0">{t.verifiableText}</p>
            <div className={commandRow}>
              <code ref={checksumCode} className={command}>
                {checksumCommand}
              </code>
              <CopyButton
                text={checksumCommand}
                copiedLabel=""
                copiedMessage={t.checksumCopied}
                manual={{ target: checksumCode, ...manualLabels }}
                ariaLabel={t.checksumCopyLabel}
                className={copy}
              >
                {t.homebrewCopy}
              </CopyButton>
            </div>
          </div>
        </details>
      </div>
    </section>
  );
}
