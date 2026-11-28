import assert from "node:assert/strict";
import { test } from "vitest";
import { dayInVietnam, seasonOn } from "#data/Season";

test("Christmas runs 15/12 to 26/12, edges included", () => {
  assert.equal(seasonOn("2026-12-14"), undefined);
  assert.equal(seasonOn("2026-12-15"), "christmas");
  assert.equal(seasonOn("2026-12-26"), "christmas");
  assert.equal(seasonOn("2026-12-27"), "newYear");
});

test("New Year runs 27/12 to 2/1 across the year boundary", () => {
  assert.equal(seasonOn("2026-12-31"), "newYear");
  assert.equal(seasonOn("2027-01-01"), "newYear");
  assert.equal(seasonOn("2027-01-02"), "newYear");
  assert.equal(seasonOn("2027-01-03"), undefined);
});

test("Tết 2027 shows 14 days before mùng 1 (6/2) to the end of mùng 6 (11/2)", () => {
  assert.equal(seasonOn("2027-01-22"), undefined);
  assert.equal(seasonOn("2027-01-23"), "tet");
  assert.equal(seasonOn("2027-02-06"), "tet");
  assert.equal(seasonOn("2027-02-11"), "tet");
  assert.equal(seasonOn("2027-02-12"), undefined);
});

test("Tết 2028 starts on 26/1, so its window opens in the first days of January", () => {
  assert.equal(seasonOn("2028-01-11"), undefined);
  assert.equal(seasonOn("2028-01-12"), "tet");
  assert.equal(seasonOn("2028-01-31"), "tet");
  assert.equal(seasonOn("2028-02-01"), undefined);
});

test("a year without a row in the table has no Tết theme", () => {
  assert.equal(seasonOn("2029-02-10"), undefined);
});

test("an ordinary day has no theme", () => {
  assert.equal(seasonOn("2027-06-15"), undefined);
  assert.equal(seasonOn("2027-11-30"), undefined);
});

test("a table given by the caller is used as is", () => {
  const table = {
    christmas: { from: "03-01", to: "03-02" },
    newYear: { from: "04-01", to: "04-02" },
    tet: { daysBeforeFirstDay: 1, daysAfterFirstDay: 0, firstDays: ["2030-05-10"] },
  };
  assert.equal(seasonOn("2030-03-02", table), "christmas");
  assert.equal(seasonOn("2030-05-09", table), "tet");
  assert.equal(seasonOn("2030-05-11", table), undefined);
});

test("the day is read in Vietnam time, not the reader's", () => {
  // 17:30 UTC on 31/12 is already 00:30 on 1/1 in Vietnam (UTC+7).
  assert.equal(dayInVietnam(new Date("2026-12-31T17:30:00Z")), "2027-01-01");
  assert.equal(dayInVietnam(new Date("2026-12-31T16:59:00Z")), "2026-12-31");
});
