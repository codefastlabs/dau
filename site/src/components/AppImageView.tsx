import { appImageSources, type AppImage } from "#data/app-images";
import type { Locale } from "#i18n/locale";

/** The picture of one app window on a gallery stage; only the first card loads at once. */
export function AppImageView({
  image,
  locale,
  alt,
  first,
}: {
  image: AppImage;
  locale: Locale;
  alt: string;
  first: boolean;
}) {
  const width = Math.round(image.width * image.scale);
  const height = Math.round(image.height * image.scale);
  return (
    <img
      {...appImageSources(image, locale)}
      width={width}
      height={height}
      alt={alt}
      loading={first ? "eager" : "lazy"}
      decoding="async"
      className={
        image.fullStage
          ? "absolute inset-0 size-full object-contain"
          : "block h-auto max-w-full drop-shadow-[0_24px_36px_rgb(0_0_0/0.45)]"
      }
      style={image.fullStage ? undefined : { width }}
    />
  );
}
