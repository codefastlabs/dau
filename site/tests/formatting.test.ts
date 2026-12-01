import assert from "node:assert/strict";
import { test } from "vitest";
import { formatDate } from "#sections/formatting";

test("a build published at 23:56 UTC reads as the next day in Vietnam", () => {
  const published = new Date("2026-11-30T23:56:00Z");
  assert.equal(formatDate(published, "vi"), "01/12/2026");
  assert.equal(formatDate(published, "en"), "December 1, 2026");
});

test("a calendar day from a data file stays that day", () => {
  assert.equal(formatDate("2026-11-30", "vi"), "30/11/2026");
  assert.equal(formatDate("2026-11-30", "en"), "November 30, 2026");
});
