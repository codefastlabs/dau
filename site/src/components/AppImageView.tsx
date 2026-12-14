import { appImageSources, type AppImage } from "#data/app-images";
import type { Locale } from "#i18n/locale";

/**
 * The picture of one app window on a stage; only the first one loads at once. The stage is a size
 * container with `--stage-pad`: the window keeps its size until the stage is too narrow or too
 * low for it, then shrinks to fit with that margin above and below.
 */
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
          ? "absolute inset-0 size-full object-contain min-[721px]:object-cover min-[721px]:object-top"
          : "block h-auto drop-shadow-[0_24px_36px_rgb(0_0_0/0.45)]"
      }
      style={
        image.fullStage
          ? undefined
          : {
              width: `min(${width}px, 100cqw, calc((100cqh - var(--stage-pad)) * ${width / height}))`,
            }
      }
    />
  );
}
