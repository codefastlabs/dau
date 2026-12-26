// The pictures of the app windows in the Cài đặt and Bắt đầu galleries and on the page after the download click (docs/internal/Website.md).
// tools/export-app-images.ts writes them to public/app/ as <name>.png and <name>@2x.png.

import type { Locale } from "#i18n/locale";

export interface AppImage {
  /** File name without extension. */
  name: string;
  /** Size of the 1x file in pixels: the whole artboard, margin around the window included. */
  width: number;
  height: number;
  /** Size of the window inside it; the stage fits the window, and the margin may spill over. */
  window?: [number, number];
  /** How large the picture shows on the stage next to its natural size (the artboard's zoom). */
  scale: number;
  /** The stage is taller for the settings window. */
  tall?: boolean;
  /** The picture is the whole stage, edge to edge. */
  fullStage?: boolean;
}

const settings = (name: string, height = 680): AppImage => ({
  name,
  width: 900,
  height,
  window: [740, 560],
  scale: 0.98,
  tall: true,
});
const onboarding = (name: string): AppImage => ({
  name,
  width: 820,
  height: 580,
  window: [720, 500],
  scale: 0.92,
});

export const appPages: readonly AppImage[] = [
  settings("settings-typing"),
  settings("settings-smart"),
  settings("settings-apps", 740),
];

export const startSteps: readonly AppImage[] = [
  { name: "dmg-window", width: 900, height: 620, window: [640, 428], scale: 1 },
  onboarding("onboarding-conflict"),
  onboarding("onboarding-enable"),
  { name: "system-dialog", width: 534, height: 438, scale: 1 },
  onboarding("onboarding-enable-done"),
  onboarding("onboarding"),
  { name: "menu-bar", width: 880, height: 540, scale: 1, fullStage: true },
];

/** Which of the three things to do each picture of `startSteps` belongs to. */
export const startJobs: readonly number[] = [1, 2, 2, 2, 2, 3, 3];

/**
 * Pictures that exist in English, saved as public/app/en/<name>.png and @2x by
 * tools/export-app-images.ts: the same artboards with their text from the String Catalogs.
 */
export const englishImages: ReadonlySet<string> = new Set([
  ...appPages.map((page) => page.name),
  ...startSteps.map((step) => step.name),
]);

/** Where the 1x and 2x files of `image` are in `locale`. */
export function appImageSources(image: AppImage, locale: Locale) {
  const folder = locale === "en" && englishImages.has(image.name) ? "/app/en" : "/app";
  return { src: `${folder}/${image.name}.png`, srcSet: `${folder}/${image.name}@2x.png 2x` };
}

/** The picture of page or step `index`; a gallery with more cards than pictures fails the build. */
export function imageAt(images: readonly AppImage[], index: number): AppImage {
  const image = images[index];
  if (!image) throw new Error(`No app picture for card ${index + 1}`);
  return image;
}
