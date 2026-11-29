import assert from "node:assert/strict";
import { encode } from "uqr";
import { test } from "vitest";
import { iconShapes } from "#data/app-icon-mark";
import distribution from "#data/distribution.json" with { type: "json" };
import { qrScene, quietZoneModules } from "#data/qr-style";
import { buildVietQRPayload } from "#data/viet-qr";

const matrix = encode(buildVietQRPayload(distribution.vietQR, { amountVnd: 50_000 }), {
  ecc: "H",
  border: 0,
}).data;
const scene = qrScene(matrix);
const modules = matrix.length;

/** Dot centres, read back from the path. */
const dots = [...scene.dotsPath.matchAll(/M([\d.]+) ([\d.]+)h\.001/g)].map(
  ([, x, y]) => [Number(x) - 0.5 - quietZoneModules, Number(y) - 0.5 - quietZoneModules] as const,
);

test("the drawing is the code plus a four-module quiet zone on each side", () => {
  assert.equal(scene.side, modules + 8);
});

test("no dot is drawn inside a finder pattern", () => {
  const far = modules - 7;
  for (const [x, y] of dots) {
    const inside = (x < 7 && y < 7) || (x >= far && y < 7) || (x < 7 && y >= far);
    assert.equal(inside, false, `dot at ${x},${y}`);
  }
  assert.equal(scene.findersPath.split("M").length - 1, 9);
});

test("the icon is centred and no dot lies under it or its one-module clearing", () => {
  const side = scene.logo.scale * 824;
  const start = scene.logo.x + scene.logo.scale * 100;
  assert.ok(Math.abs(start + side / 2 - scene.side / 2) < 1e-9);
  assert.ok(Math.abs(side / modules - 0.22) < 1e-9);
  for (const [x, y] of dots) {
    const left = x + quietZoneModules;
    const top = y + quietZoneModules;
    const clear = left + 1 <= start - 1 || left >= start + side + 1;
    const clearY = top + 1 <= start - 1 || top >= start + side + 1;
    assert.ok(clear || clearY, `dot at ${x},${y} is under the icon`);
  }
});

test("every other dark module is a dot", () => {
  const far = modules - 7;
  let dark = 0;
  matrix.forEach((row, y) =>
    row.forEach((on, x) => {
      const finder = (x < 7 && y < 7) || (x >= far && y < 7) || (x < 7 && y >= far);
      if (on && !finder) dark++;
    }),
  );
  assert.ok(dots.length < dark);
  assert.ok(dots.length > dark * 0.85, "the clearing hides only a small share of the code");
});

test("the icon has its plate, letter, circumflex and acute from AppIcon.svg", () => {
  assert.deepEqual(
    iconShapes.map((shape) => shape.fill),
    ["#10285A", "#F6F1E7", "#F6F1E7", "#E0533D"],
  );
});
