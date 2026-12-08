import { track } from "#analytics/tracking";
import { CopyButton } from "#components/CopyButton";
import { DownloadButton } from "#components/DownloadButton";
import { DownloadIcon } from "#components/Icons";
import { downloadUrl, homebrewCask, offeredBuild } from "#data/site-data";
import { format } from "#i18n/locale";
import { homebrewCommand, releasesUrl, repositoryUrl } from "#links";
import { TonePlacement } from "#models/TonePlacement";
import type { SectionProps } from "#sections/context";
import { formatMegabytes } from "#sections/formatting";

/**
 * Brings the first-open steps into view, which a Homebrew install needs as much as a download.
 * The page moves with scrollIntoView and replaceState, not a hash navigation, which would cancel
 * a download in progress.
 */
function showFirstOpen() {
  const steps = document.getElementById("first-open");
  if (!steps) return;
  history.replaceState(null, "", "#first-open");
  steps.scrollIntoView();
}

/** 2. Hero: the one idea of the page, the main buttons and the typing animation. */
export function Hero({ locale, messages, pageUrl }: SectionProps) {
  const t = messages.hero;
  const d = messages.download;
  const requirements = format(t.requirements, {
    version: offeredBuild?.shortVersion ?? d.versionPlaceholder,
    size: offeredBuild?.lengthBytes
      ? format(d.sizeValue, { size: formatMegabytes(offeredBuild.lengthBytes, locale) })
      : d.sizePlaceholder,
  });
  // Without a build in the feed the button leads to the releases page, which has no steps to show.
  const downloadsFile = downloadUrl !== releasesUrl;
  return (
    <section id="top">
      <div className="mx-auto box-border grid max-w-[1168px] grid-cols-1 items-center gap-14 px-6 pt-12 pb-24 min-[901px]:min-h-[calc(80svh-73px)] min-[901px]:grid-cols-[minmax(0,1fr)_minmax(0,1.1fr)] min-[901px]:content-center min-[901px]:gap-16 min-[901px]:py-16">
        <div className="flex min-w-0 flex-col gap-6">
          <span className="text-[13px] font-bold tracking-[1px] text-ink-soft uppercase">
            {t.eyebrow}
            <span className="max-[640px]:hidden">{t.eyebrowSuffix}</span>
          </span>
          <h1 className="m-0 text-[clamp(42px,5.6vw,72px)] leading-[1.02] font-extrabold tracking-[-2px] text-balance text-charcoal [html[lang=en]_&]:text-[clamp(42px,5.6vw,64px)]">
            {t.title}
          </h1>
          <p className="m-0 max-w-[560px] text-[19px] leading-[1.55] text-pretty text-slate">
            {t.subtitle}
          </p>
          <div className="flex flex-col gap-3">
            <div className="flex flex-wrap gap-3">
              <DownloadButton
                href={downloadUrl}
                onClick={() => {
                  track("download_click", { locale });
                  if (downloadsFile) showFirstOpen();
                }}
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
          <div className="flex flex-col gap-1.5">
            <span className="text-sm text-muted">{requirements}</span>
            {homebrewCask ? (
              <div className="mt-1 box-border inline-flex max-w-full items-center gap-2 self-start rounded-full bg-ink/6 py-[3px] pr-[3px] pl-3 non-mac:hidden">
                <code className="min-w-0 font-mono text-[13px] leading-normal wrap-anywhere text-ink">
                  {homebrewCommand}
                </code>
                <CopyButton
                  text={homebrewCommand}
                  copiedMessage={d.homebrewCopied}
                  ariaLabel={d.homebrewCopyLabel}
                  onCopied={() => {
                    track("homebrew_copy", { locale });
                    showFirstOpen();
                  }}
                  className="box-border inline-flex h-[26px] flex-none cursor-pointer items-center rounded-full border-0 bg-ink/10 px-[11px] text-[13px] font-semibold text-ink"
                >
                  {d.homebrewCopy}
                </CopyButton>
              </div>
            ) : null}
          </div>
        </div>
        <div className="flex min-w-0 justify-center">
          <TonePlacement messages={messages} />
        </div>
      </div>
    </section>
  );
}
