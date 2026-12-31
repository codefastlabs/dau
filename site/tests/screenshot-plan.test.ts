import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { test } from "vitest";
import { pageSections, planShots, wholePageNames } from "#tools/screenshot-plan";

test("by default every section and every whole page are shot in both languages and widths", () => {
  const shots = planShots();
  assert.equal(shots.length, 2 * (pageSections.length + wholePageNames.length) * 2);
  assert.equal(new Set(shots.map((shot) => shot.file)).size, shots.length);
});

test("file names are language-section-width", () => {
  const files = planShots(["why"]).map((shot) => shot.file);
  assert.deepEqual(files, [
    "vi-why-1280.png",
    "vi-why-390.png",
    "en-why-1280.png",
    "en-why-390.png",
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

test("a section of another page is shot at that page's address", () => {
  const paths = new Set(planShots(["typing-table"]).map((shot) => shot.path));
  assert.deepEqual([...paths], ["/guide", "/en/guide"]);
});

test("a whole page is shot at its own address", () => {
  const paths = new Set(planShots(["page-downloading"]).map((shot) => shot.path));
  assert.deepEqual([...paths], ["/downloading", "/en/downloading"]);
});

test("--section leaves out the whole pages and keeps page order", () => {
  const targets = new Set(planShots(["why", "faq"]).map((shot) => shot.target));
  assert.deepEqual([...targets], ["faq", "why"]);
});

test("an unknown section is an error naming the valid ones", () => {
  assert.throws(() => planShots(["nope"]), /nope.*nav, top, compare/);
});

test("the section list matches the ids in src/sections, plus the nav bar", () => {
  const dir = new URL("../src/sections/", import.meta.url);
  const found = readdirSync(dir)
    .filter((name) => name.endsWith(".tsx"))
    .flatMap((name) =>
      [
        ...readFileSync(new URL(name, dir), "utf8").matchAll(
          /<[Ss]ection(?: opensPage)? id="([^"]+)"/g,
        ),
      ].map((match) => match[1]),
    );
  // The sticky bar is a <header id="nav">, not a section.
  assert.deepEqual([...found].sort(), pageSections.filter((id) => id !== "nav").sort());
});
