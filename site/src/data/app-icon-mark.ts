// The app icon's shapes (Resources/Brand/AppIcon.svg), flat and without the shadow filter, for
// the logo in the middle of the donation QR code.

import appIconSvg from "../../../Resources/Brand/AppIcon.svg?raw";

export interface IconShape {
  d: string;
  fill: string;
}

/** The icon's rounded plate sits 100 px inside the 1024 px canvas and is 824 px wide. */
export const plateOrigin = 100;
export const plateSide = 824;

function shapeOf(id: string): IconShape {
  const tag = new RegExp(`<path id="${id}"[^>]*>`).exec(appIconSvg)?.[0];
  const fill = tag && /\sfill="([^"]+)"/.exec(tag)?.[1];
  const d = tag && /\sd="([^"]+)"/.exec(tag)?.[1];
  if (!fill || !d) throw new Error(`AppIcon.svg has no path "${id}".`);
  return { d, fill };
}

/** Plate, letter a, circumflex and acute, in drawing order. */
export const iconShapes: readonly IconShape[] = ["plate", "a", "circumflex", "acute"].map(shapeOf);
