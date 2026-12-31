import { AppImageView } from "#components/AppImageView";
import { Gallery, GalleryCard } from "#components/Gallery";
import { pageTop, SectionHeading } from "#components/SectionHeading";
import { imageAt, startJobs, startSteps } from "#data/app-images";
import { offeredBuild } from "#data/site-data";
import { format } from "#i18n/locale";
import type { SectionProps } from "#sections/context";
import { formatMegabytes } from "#sections/formatting";
import { DownloadButton } from "#components/DownloadButton";

/**
 * Get started: three things to do between the download and typing, in seven pictures of what the
 * reader sees.
 */
export function Start(props: SectionProps) {
  const { locale, messages } = props;
  const t = messages.start;
  const d = messages.download;
  const requirements = format(t.requirements, {
    version: offeredBuild?.shortVersion ?? d.versionPlaceholder,
    size: offeredBuild?.lengthBytes
      ? format(d.sizeValue, { size: formatMegabytes(offeredBuild.lengthBytes, locale) })
      : d.sizePlaceholder,
  });
  return (
    <section id="start">
      <div className={`mx-auto box-content max-w-[1120px] px-6 ${pageTop}`}>
        <SectionHeading
          opensPage
          balanced
          eyebrow={t.eyebrow}
          title={t.title}
          titleTail={t.titleTail}
          lead={t.lead}
        />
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
              {...props}
              className="box-border inline-flex h-[52px] items-center justify-center gap-2.5 rounded-full border-0 bg-action px-7 text-[17px] font-bold text-on-action no-underline"
            >
              {t.download}
            </DownloadButton>
            <span className="text-[15px] text-slate">{requirements}</span>
          </>
        }
      >
        {t.steps.map((step, position) => (
          <GalleryCard
            key={step.title}
            heading="h2"
            label={format(t.step, { number: startJobs[position] ?? "" })}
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
