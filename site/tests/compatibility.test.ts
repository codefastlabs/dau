import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { test } from "vitest";
import { groupByCategory, splitCompatibility, type CompatibilityEntry } from "#data/compatibility";
import {
  compatibilityCounts,
  measuredAppCount,
  measuredAppGroups,
  untestedApps,
} from "#data/site-data";
import { siteDir } from "#tools/text-sources";

const entries: CompatibilityEntry[] = [
  { name: "Right", measured: true, inPlaceCorrect: true },
  { name: "Right too", measured: true, inPlaceCorrect: true, suggestUnderline: false },
  { name: "Underlined", measured: true, inPlaceCorrect: false, suggestUnderline: true },
  { name: "Web page", measured: true, inPlaceCorrect: false, underlineCorrect: true },
  { name: "Partly", measured: true, inPlaceCorrect: false },
  { name: { vi: "Chưa rõ", en: "Unclear" }, measured: true },
  { name: "Not measured", measured: false },
  { name: "Never listed as measured" },
];

test("the measured apps split into verified, underlined and the rest, adding up to the total", () => {
  const split = splitCompatibility(entries);
  assert.equal(split.measured, 6);
  assert.deepEqual(
    split.verified.map((app) => app.name),
    ["Right", "Right too"],
  );
  assert.deepEqual(
    split.underlined.map((app) => app.name),
    ["Underlined", "Web page"],
  );
  assert.equal(split.unverified.length, 2);
  assert.equal(split.verified.length + split.underlined.length + split.unverified.length, 6);
});

test("an app with both a correct in-place result and an underline suggestion counts once", () => {
  const split = splitCompatibility([
    { name: "Both", measured: true, inPlaceCorrect: true, suggestUnderline: true },
  ]);
  assert.equal(split.verified.length, 0);
  assert.equal(split.underlined.length, 1);
  assert.equal(split.unverified.length, 0);
});

test("a web page right both ways counts as right in place", () => {
  const split = splitCompatibility([
    { name: "Both ways", measured: true, inPlaceCorrect: true, underlineCorrect: true },
  ]);
  assert.equal(split.verified.length, 1);
  assert.equal(split.underlined.length, 0);
});

test("CompatibilityList.json: the three groups add up to the measured apps", () => {
  const { verified, underlined, unverified } = compatibilityCounts;
  assert.equal(verified + underlined + unverified, measuredAppCount);
});

test("every measured app is in a category, once, with the result it is counted under", () => {
  for (const locale of ["vi", "en"] as const) {
    const apps = measuredAppGroups(locale).flatMap((group) => group.apps);
    assert.equal(new Set(apps.map(({ name }) => name)).size, measuredAppCount);
    const count = (result: string) => apps.filter((app) => app.result === result).length;
    assert.deepEqual(
      [count("right"), count("underline"), count("wrong")],
      [
        compatibilityCounts.verified,
        compatibilityCounts.underlined,
        compatibilityCounts.unverified,
      ],
    );
  }
});

const categoryOf = {
  Right: "browsers",
  "Right too": "browsers",
  Underlined: "terminals",
  "Web page": "documents",
  Partly: "browsers",
  Unclear: "documents",
};

test("a measured app without a category fails loudly", () => {
  const { "Right too": _, ...missing } = categoryOf;
  assert.throws(() => groupByCategory(entries, missing, "en"), /Right too/);
});

test("a measured app in an unknown category fails loudly", () => {
  assert.throws(
    () => groupByCategory(entries, { ...categoryOf, "Right too": "games" }, "en"),
    /unknown category for: Right too/,
  );
});

test("groups follow the page's order: right apps first, then the exceptions, each by name", () => {
  assert.deepEqual(
    groupByCategory(
      [{ name: "Another", measured: true, inPlaceCorrect: true }, ...entries],
      {
        ...categoryOf,
        Another: "browsers",
      },
      "vi",
    ),
    [
      {
        category: "browsers",
        apps: [
          { name: "Another", result: "right" },
          { name: "Right", result: "right" },
          { name: "Right too", result: "right" },
          { name: "Partly", result: "wrong" },
        ],
      },
      {
        category: "documents",
        apps: [
          { name: "Web page", result: "underline" },
          { name: "Chưa rõ", result: "wrong" },
        ],
      },
      { category: "terminals", apps: [{ name: "Underlined", result: "underline" }] },
    ],
  );
});

test("an app macOS names in Vietnamese shows that name in vi and the English name in en", () => {
  const names = (locale: "vi" | "en") =>
    measuredAppGroups(locale).flatMap((group) => group.apps.map(({ name }) => name));
  assert.ok(names("vi").includes("Ghi chú"));
  assert.ok(!names("vi").includes("Notes"));
  assert.ok(names("en").includes("Notes"));
});

test("every app listed as not tested is marked so in Compatibility.md", () => {
  const rows = readFileSync(join(siteDir, "../docs/internal/Compatibility.md"), "utf8")
    .split("\n")
    .map((line) => line.split("|").map((cell) => cell.trim()));
  for (const { name } of untestedApps) {
    const row = rows.find((cells) => cells.length === 7 && cells[2] === name);
    assert.ok(row, `Compatibility.md has no row for ${name}`);
    assert.match(row[5] ?? "", /chưa đo/, `${name} has been tested`);
  }
});
