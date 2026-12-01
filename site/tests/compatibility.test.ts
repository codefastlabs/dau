import assert from "node:assert/strict";
import { test } from "vitest";
import { groupByCategory, splitCompatibility, type CompatibilityEntry } from "#data/compatibility";
import {
  compatibilityCounts,
  measuredAppCount,
  unverifiedApps,
  verifiedAppGroups,
  verifiedApps,
} from "#data/site-data";
import { en } from "#i18n/en";
import { vi } from "#i18n/vi";

const entries: CompatibilityEntry[] = [
  { name: "Right", measured: true, inPlaceCorrect: true },
  { name: "Right too", measured: true, inPlaceCorrect: true, suggestUnderline: false },
  { name: "Underlined", measured: true, inPlaceCorrect: false, suggestUnderline: true },
  { name: "Partly", measured: true, inPlaceCorrect: false },
  { name: { vi: "Chưa rõ", en: "Unclear" }, measured: true },
  { name: "Not measured", measured: false },
  { name: "Never listed as measured" },
];

test("the measured apps split into verified, suggested and the rest, adding up to the total", () => {
  const split = splitCompatibility(entries);
  assert.equal(split.measured, 5);
  assert.deepEqual(
    split.verified.map((app) => app.name),
    ["Right", "Right too"],
  );
  assert.deepEqual(
    split.suggested.map((app) => app.name),
    ["Underlined"],
  );
  assert.equal(split.unverified.length, 2);
  assert.equal(split.verified.length + split.suggested.length + split.unverified.length, 5);
});

test("an app with both a correct in-place result and an underline suggestion counts once", () => {
  const split = splitCompatibility([
    { name: "Both", measured: true, inPlaceCorrect: true, suggestUnderline: true },
  ]);
  assert.equal(split.verified.length, 0);
  assert.equal(split.suggested.length, 1);
  assert.equal(split.unverified.length, 0);
});

test("CompatibilityList.json: the three groups add up to the measured apps", () => {
  const { verified, suggested, unverified } = compatibilityCounts;
  assert.equal(verified + suggested + unverified, measuredAppCount);
});

test("every verified app is in a category, once", () => {
  for (const locale of ["vi", "en"] as const) {
    const grouped = verifiedAppGroups(locale).flatMap((group) => group.apps);
    assert.deepEqual([...grouped].sort(), [...verifiedApps(locale)].sort());
  }
});

test("a verified app without a category fails loudly", () => {
  const verified = splitCompatibility(entries).verified;
  assert.throws(() => groupByCategory(verified, { Right: "browsers" }, "en"), /Right too/);
});

test("a verified app in an unknown category fails loudly", () => {
  const verified = splitCompatibility(entries).verified;
  assert.throws(
    () => groupByCategory(verified, { Right: "browsers", "Right too": "games" }, "en"),
    /Right too/,
  );
});

test("apps are grouped in the category order, names in alphabetical order, empty groups left out", () => {
  const verified = splitCompatibility([
    { name: "Zed", measured: true, inPlaceCorrect: true },
    { name: "Safari", measured: true, inPlaceCorrect: true },
    { name: "Arc", measured: true, inPlaceCorrect: true },
  ]).verified;
  assert.deepEqual(
    groupByCategory(verified, { Zed: "codeEditors", Safari: "browsers", Arc: "browsers" }, "en"),
    [
      { category: "browsers", apps: ["Arc", "Safari"] },
      { category: "codeEditors", apps: ["Zed"] },
    ],
  );
});

test("every measured app that is neither verified nor suggested has a reason in both languages", () => {
  for (const [locale, messages] of [
    ["vi", vi],
    ["en", en],
  ] as const) {
    const reasons: Record<string, string> = messages.measured.unverifiedReasons;
    for (const { key } of unverifiedApps(locale)) {
      assert.ok(reasons[key], `${locale}: no reason for ${key}`);
    }
  }
});

test("an app macOS names in Vietnamese shows that name in vi and the English name in en", () => {
  assert.ok(verifiedApps("vi").includes("Ghi chú"));
  assert.ok(!verifiedApps("vi").includes("Notes"));
  assert.ok(verifiedApps("en").includes("Notes"));
});
