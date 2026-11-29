// How the donation QR code is drawn: round dots, rounded finder patterns and the app icon in the
// middle, all Ink on white with a four-module quiet zone. The page's SVG and the PNG download
// both draw this scene, so they cannot differ. Error correction H (30% of the code) covers the
// modules the icon hides.

import { plateOrigin, plateSide } from "#data/app-icon-mark";

export const quietZoneModules = 4;
const finderModules = 7;
const dotDiameterModules = 0.84;
const logoShareOfCode = 0.22;
const logoClearingModules = 1;

export const inkColor = "#10285A";
export const paperColor = "#FFFFFF";

export interface QrScene {
  /** Width and height of the drawing in modules, quiet zone included. */
  side: number;
  /** Zero-length segments; stroked with this width and round caps they are the dots. */
  dotsPath: string;
  dotWidth: number;
  /** The three finder patterns; fill with the even-odd rule. */
  findersPath: string;
  /** Where the icon goes and how its 1024 px canvas maps onto it. */
  logo: { x: number; y: number; scale: number };
}

function roundedRect(x: number, y: number, side: number, radius: number): string {
  const far = x + side;
  const bottom = y + side;
  return (
    `M${x + radius} ${y}H${far - radius}A${radius} ${radius} 0 0 1 ${far} ${y + radius}` +
    `V${bottom - radius}A${radius} ${radius} 0 0 1 ${far - radius} ${bottom}` +
    `H${x + radius}A${radius} ${radius} 0 0 1 ${x} ${bottom - radius}` +
    `V${y + radius}A${radius} ${radius} 0 0 1 ${x + radius} ${y}Z`
  );
}

/** Outer ring, the white gap inside it and the 3×3 centre, from one corner. */
function finder(x: number, y: number): string {
  return (
    roundedRect(x, y, 7, 2.2) +
    roundedRect(x + 1, y + 1, 5, 1.3) +
    roundedRect(x + 2, y + 2, 3, 0.9)
  );
}

function inFinder(x: number, y: number, modules: number): boolean {
  const far = modules - finderModules;
  const nearX = x < finderModules;
  const nearY = y < finderModules;
  return (nearX && nearY) || (x >= far && nearY) || (nearX && y >= far);
}

/** Lays out a square matrix of dark modules (`true`) as the scene to draw. */
export function qrScene(matrix: readonly (readonly boolean[])[]): QrScene {
  const modules = matrix.length;
  const side = modules + 2 * quietZoneModules;
  const logoSide = logoShareOfCode * modules;
  const logoStart = (side - logoSide) / 2;
  const clearStart = logoStart - logoClearingModules;
  const clearEnd = logoStart + logoSide + logoClearingModules;
  let dotsPath = "";
  matrix.forEach((row, y) =>
    row.forEach((dark, x) => {
      if (!dark || inFinder(x, y, modules)) return;
      const left = x + quietZoneModules;
      const top = y + quietZoneModules;
      const underLogo =
        left + 1 > clearStart && left < clearEnd && top + 1 > clearStart && top < clearEnd;
      if (!underLogo) dotsPath += `M${left + 0.5} ${top + 0.5}h.001`;
    }),
  );
  const far = quietZoneModules + modules - finderModules;
  const scale = logoSide / plateSide;
  return {
    side,
    dotsPath,
    dotWidth: dotDiameterModules,
    findersPath:
      finder(quietZoneModules, quietZoneModules) +
      finder(far, quietZoneModules) +
      finder(quietZoneModules, far),
    logo: {
      x: logoStart - plateOrigin * scale,
      y: logoStart - plateOrigin * scale,
      scale,
    },
  };
}
