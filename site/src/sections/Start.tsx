import { track } from "#analytics/tracking";
import { AppImageView } from "#components/AppImageView";
import { DownloadIcon } from "#components/Icons";
import { Gallery, GalleryCard } from "#components/Gallery";
import { SectionHeading } from "#components/SectionHeading";
import { imageAt, startSteps } from "#data/app-images";
import { downloadUrl, offeredBuild } from "#data/site-data";
import { format } from "#i18n/locale";
import type { SectionProps } from "#sections/context";
import { formatMegabytes } from "#sections/formatting";
import { DownloadButton } from "#components/DownloadButton";

/** 6. Get started: seven steps from the download to typing, each a picture of what the reader sees. */
export function Start({ locale, messages, pageUrl }: SectionProps) {
  const t = messages.start;
  const d = messages.download;
  const requirements = format(messages.hero.requirements, {
    version: offeredBuild?.shortVersion ?? d.versionPlaceholder,
    size: offeredBuild?.lengthBytes
      ? format(d.sizeValue, { size: formatMegabytes(offeredBuild.lengthBytes, locale) })
      : d.sizePlaceholder,
  });
  return (
    <section id="start">
      <div className="mx-auto box-content max-w-[1120px] px-6 pt-[clamp(112px,11.25vw,144px)]">
        <SectionHeading eyebrow={t.eyebrow} title={t.title} titleTail={t.titleTail} />
      </div>
      <Gallery
        as="ol"
        label={t.eyebrow}
        count={t.steps.length}
        previousLabel={t.previous}
        nextLabel={t.next}
        action={
          <>
            <DownloadButton
              href={downloadUrl}
              onClick={() => track("download_click", { locale })}
              withIcon
              className="box-border inline-flex h-[52px] items-center justify-center gap-2.5 rounded-full border-0 bg-action px-7 text-[17px] font-bold text-on-action no-underline"
              copyLabel={messages.copyLink.label}
              copiedMessage={messages.copyLink.copied}
              pageUrl={pageUrl}
            >
              <DownloadIcon />
              {t.download}
            </DownloadButton>
            <span className="text-[15px] text-slate">{requirements}</span>
          </>
        }
      >
        {t.steps.map((step, position) => (
          <GalleryCard
            key={step.title}
            label={format(t.step, { number: position + 1 })}
            title={step.title}
            text={step.text}
          >
            <AppImageView
              image={imageAt(startSteps, position)}
              locale={locale}
              alt={step.alt}
              first={position === 0}
            />
          </GalleryCard>
        ))}
      </Gallery>
      <div className="h-[clamp(112px,11.25vw,144px)]" />
    </section>
  );
}
