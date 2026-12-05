import assert from "node:assert/strict";
import { runInNewContext } from "node:vm";
import { test } from "vitest";
import { typingExample } from "#data/examples";
import { momentAt, momentScript, moments, timeOfDay } from "#data/moment";

/** An instant whose hour on the machine's own clock is `hour`:`minute`, on a day outside every festival. */
const localTime = (hour: number, minute: number) => new Date(2027, 5, 15, hour, minute);

test("time of day changes at 05:00, 11:00, 13:00, 18:00 and 22:00 on the reader's clock", () => {
  const cases: [number, number, string][] = [
    [4, 59, "late"],
    [5, 0, "morning"],
    [10, 59, "morning"],
    [11, 0, "noon"],
    [12, 59, "noon"],
    [13, 0, "afternoon"],
    [17, 59, "afternoon"],
    [18, 0, "evening"],
    [21, 59, "evening"],
    [22, 0, "late"],
    [23, 59, "late"],
    [0, 0, "late"],
  ];
  for (const [hour, minute, expected] of cases) {
    assert.equal(momentAt(localTime(hour, minute)), expected, `${hour}:${minute}`);
  }
  assert.deepEqual([4, 5, 10, 11, 12, 13, 17, 18, 21, 22].map(timeOfDay), [
    "late",
    "morning",
    "morning",
    "noon",
    "noon",
    "afternoon",
    "afternoon",
    "evening",
    "evening",
    "late",
  ]);
});

/** 12:00 in Vietnam (UTC+7) on a calendar day. */
const noonInVietnam = (day: string) => new Date(`${day}T05:00:00Z`);

test("each festival shows from its first to its last day in Vietnam", () => {
  const cases: [string, string][] = [
    ["2026-12-14", "noon"],
    ["2026-12-15", "christmas"],
    ["2026-12-26", "christmas"],
    ["2026-12-27", "new-year"],
    ["2027-01-02", "new-year"],
    ["2027-01-03", "noon"],
    ["2027-01-22", "noon"],
    ["2027-01-23", "tet"],
    ["2027-02-11", "tet"],
    ["2027-02-12", "noon"],
    ["2028-01-12", "tet"],
    ["2028-01-31", "tet"],
    ["2028-02-01", "noon"],
  ];
  for (const [day, expected] of cases) {
    assert.equal(momentAt(noonInVietnam(day), 12), expected, day);
  }
});

test("a festival wins over every part of the day", () => {
  for (const hour of [0, 4, 5, 11, 13, 18, 22, 23]) {
    assert.equal(momentAt(noonInVietnam("2026-12-20"), hour), "christmas");
    assert.equal(momentAt(noonInVietnam("2027-02-06"), hour), "tet");
  }
});

test("the festival follows the date in Vietnam, the part of the day the reader's own hour", () => {
  // 23:30 on 22/1/2027 in UTC-5 is 11:30 on 23/1 in Vietnam, the first day of Tết's window.
  assert.equal(momentAt(new Date("2027-01-23T04:30:00Z"), 23), "tet");
  // The same reader a day earlier, 23:30 on 21/1, is still on 22/1 in Vietnam: no festival, local night.
  assert.equal(momentAt(new Date("2027-01-22T04:30:00Z"), 23), "late");
  // 23:30 in Vietnam on 14/12 is the 16:30 of the same day in UTC; one hour later the window opens.
  assert.equal(momentAt(new Date("2026-12-14T16:30:00Z"), 16), "afternoon");
  assert.equal(momentAt(new Date("2026-12-14T17:00:00Z"), 0), "christmas");
});

test("every moment has both lines of its sentence in the typing examples", () => {
  assert.equal(new Set(moments).size, 9);
  for (const moment of moments) {
    for (const line of [1, 2]) {
      const example = typingExample(`hero-${moment}-${line}`);
      assert.ok(example.frames?.length, `hero-${moment}-${line} has frames`);
    }
  }
});

test("the head script picks the same moment as momentAt", () => {
  const script = momentScript();
  const pick = (instant: Date) => {
    class FixedDate extends Date {
      constructor() {
        super(instant);
      }
    }
    let chosen: string | undefined;
    runInNewContext(script, {
      Date: FixedDate,
      document: {
        documentElement: {
          setAttribute: (name: string, value: string) => {
            assert.equal(name, "data-moment");
            chosen = value;
          },
        },
      },
    });
    return chosen;
  };
  let checked = 0;
  const seen = new Set<string | undefined>();
  for (
    let time = Date.UTC(2026, 10, 25);
    time < Date.UTC(2028, 2, 5);
    time += 5 * 3600_000 + 17 * 60_000
  ) {
    const instant = new Date(time);
    const expected = momentAt(instant);
    assert.equal(pick(instant), expected, instant.toISOString());
    seen.add(expected);
    checked += 1;
  }
  assert.ok(checked > 2000);
  assert.deepEqual([...seen].toSorted(), [...moments].filter((m) => m !== "default").toSorted());
});

test("the head script leaves the page without a moment when it fails", () => {
  let set = false;
  runInNewContext(momentScript(), {
    Date,
    Intl: undefined,
    document: { documentElement: { setAttribute: () => (set = true) } },
  });
  assert.equal(set, false);
});
