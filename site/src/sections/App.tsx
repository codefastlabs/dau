import { Gallery, GalleryCard } from "#components/Gallery";
import { AppImageView } from "#components/AppImageView";
import { SectionHeading } from "#components/SectionHeading";
import { appPages, imageAt } from "#data/app-images";
import type { SectionProps } from "#sections/context";

/** The Dấu app: a gallery of three pages, one settings pane each. */
export function App({ locale, messages }: SectionProps) {
  const t = messages.app;
  return (
    <section id="app">
      <div className="mx-auto box-content max-w-[1120px] px-6 pt-[clamp(112px,11.25vw,144px)]">
        <SectionHeading
          balanced
          eyebrow={t.eyebrow}
          title={t.title}
          titleTail={t.titleTail}
          lead={t.lead}
        />
      </div>
      <Gallery
        label={t.eyebrow}
        count={t.pages.length}
        previousLabel={t.previous}
        nextLabel={t.next}
      >
        {t.pages.map((page, position) => (
          <GalleryCard
            key={page.label}
            label={page.label}
            title={page.title}
            text={page.text}
            tall={imageAt(appPages, position).tall}
          >
            <AppImageView
              image={imageAt(appPages, position)}
              locale={locale}
              alt={page.alt}
              first={position === 0}
            />
          </GalleryCard>
        ))}
      </Gallery>
      <div className="h-[clamp(112px,11.25vw,144px)]" />
    </section>
  );
}
