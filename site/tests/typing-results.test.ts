import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { test } from "vitest";
import measurements from "#data/measurements.json" with { type: "json" };
import {
  busySample,
  momentResults,
  typedPlaces,
  typingMoments,
  type CaseResults,
} from "#data/typing-results";
import { en } from "#i18n/en";
import { vi } from "#i18n/vi";
import { siteDir } from "#tools/text-sources";

/** The cases the typing run types: id to the text each has to leave. */
const expected = new Map(
  readFileSync(join(siteDir, "../scripts/selftest/typing/regression-cases.tsv"), "utf8")
    .split("\n")
    .filter((line) => line && !line.startsWith("#"))
    .map((line) => line.split("\t"))
    .map(([id, , , expect]) => [id, expect] as const),
);

const results: CaseResults = {
  undo: { right: ["safari", "zed"], wrong: ["notes"] },
  redo: { right: ["safari", "notes"], wrong: [] },
  other: { right: ["mail"], wrong: [] },
};

test("a place is right when it is right in every case of the moment typed there", () => {
  const [moment] = momentResults(results, [{ id: "both", cases: ["undo", "redo"], sample: "a" }]);
  assert.deepEqual(moment?.places, [
    { app: "safari", right: true },
    { app: "zed", right: true },
    { app: "notes", right: false },
  ]);
});

test("a moment whose cases the run did not type is left out", () => {
  const moments = [
    { id: "typed", cases: ["other", "not typed"], sample: "a" },
    { id: "not typed", cases: ["not typed"], sample: "b" },
  ];
  assert.deepEqual(
    momentResults(results, moments).map(({ id }) => id),
    ["typed"],
  );
});

test("the places of a run are listed once, in the order typed", () => {
  assert.deepEqual(typedPlaces(results), ["safari", "zed", "notes", "mail"]);
});

test("every moment names cases of the typing run, and its sample is text one of them types", () => {
  for (const { id, cases, sample } of typingMoments) {
    for (const name of cases) assert.ok(expected.has(name), `${id}: no case ${name}`);
    assert.ok(
      cases.some((name) => expected.get(name)?.includes(sample)),
      `${id}: no case types “${sample}”`,
    );
  }
});

test("the busy sample opens the text typed under heavy load", () => {
  const script = readFileSync(join(siteDir, "../scripts/selftest/load/run.sh"), "utf8");
  assert.ok(script.includes(`TEXT_EXPECT='${busySample}`));
});

test("every moment and every place of the release's run has a name in both languages", () => {
  for (const { moments, places } of [vi.tests, en.tests]) {
    for (const { id } of typingMoments) assert.ok(id in moments, `no name for ${id}`);
    for (const app of typedPlaces(measurements.typing.cases))
      assert.ok(app in places, `no name for ${app}`);
  }
});

test("the release's run has a result for most moments", () => {
  assert.ok(momentResults(measurements.typing.cases).length >= 7);
});
