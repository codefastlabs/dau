import { appImageSources, type AppImage } from "#data/app-images";
import type { Locale } from "#i18n/locale";

/**
 * The picture of one app artboard on a stage; `first` loads at once, for a picture near the top of its page. The stage is a
 * size container with `--stage-pad`: the window keeps its size until the stage is too narrow or
 * too low for it, then shrinks to fit with that margin above and below. The transparent margin
 * of the artboard around the window may spill past the stage, which clips it.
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
  const [windowWidth, windowHeight] = image.window ?? [image.width, image.height];
  const windowShare = windowWidth / image.width;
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
          : "block h-auto max-w-none flex-none"
      }
      style={
        image.fullStage
          ? undefined
          : {
              width: `min(${width}px, calc(100cqw / ${windowShare}), calc((100cqh - var(--stage-pad)) * ${windowWidth / windowHeight / windowShare}))`,
            }
      }
    />
  );
}
