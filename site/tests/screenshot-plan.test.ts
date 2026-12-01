import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { test } from "vitest";
import { pageSections, planShots } from "#tools/screenshot-plan";

test("by default every section and the whole page are shot in both languages, widths and schemes", () => {
  const shots = planShots();
  assert.equal(shots.length, 2 * (pageSections.length + 1) * 2 * 2);
  assert.equal(new Set(shots.map((shot) => shot.file)).size, shots.length);
});

test("file names are language-section-width-scheme", () => {
  const files = planShots(["why"]).map((shot) => shot.file);
  assert.deepEqual(files, [
    "vi-why-1280-light.png",
    "vi-why-1280-dark.png",
    "vi-why-390-light.png",
    "vi-why-390-dark.png",
    "en-why-1280-light.png",
    "en-why-1280-dark.png",
    "en-why-390-light.png",
    "en-why-390-dark.png",
  ]);
});

test("Vietnamese is shot from / and English from /en", () => {
  const paths = new Map(planShots(["faq"]).map((shot) => [shot.language, shot.path]));
  assert.deepEqual(
    [...paths],
    [
      ["vi", "/"],
      ["en", "/en"],
    ],
  );
});

test("--section leaves out the whole page and keeps page order", () => {
  const targets = new Set(planShots(["faq", "why"]).map((shot) => shot.target));
  assert.deepEqual([...targets], ["why", "faq"]);
});

test("an unknown section is an error naming the valid ones", () => {
  assert.throws(() => planShots(["nope"]), /nope.*top, why/);
});

test("the section list matches the ids in src/sections", () => {
  const dir = new URL("../src/sections/", import.meta.url);
  const found = readdirSync(dir)
    .filter((name) => name.endsWith(".tsx"))
    .flatMap((name) =>
      [...readFileSync(new URL(name, dir), "utf8").matchAll(/<[Ss]ection id="([^"]+)"/g)].map(
        (match) => match[1],
      ),
    );
  assert.deepEqual([...found].sort(), [...pageSections].sort());
});
