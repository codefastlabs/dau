import assert from "node:assert/strict";
import { test } from "vitest";
import { typingExample, typingFrames } from "#data/examples";
import { keySteps } from "#models/AppReceives";
import { cut, keyStretches, rangeOf } from "#models/scroll-schedule";

const stretches = keyStretches(keySteps(typingFrames(typingExample("three-ways-viet"))));

test("the keys and Space follow one another without a gap, inside the scroll", () => {
  assert.equal(stretches.length, 7);
  stretches.slice(1).forEach((stretch, index) => {
    assert.ok(Math.abs(stretch.start - (stretches[index]?.end ?? 0)) < 1e-9);
  });
  assert.ok((stretches[0]?.start ?? 0) > 0);
  assert.ok((stretches.at(-1)?.end ?? 100) < 100);
});

test("a key that replaces letters lasts twice as long as one that types a letter", () => {
  const length = (index: number) => (stretches[index]?.end ?? 0) - (stretches[index]?.start ?? 0);
  assert.ok(Math.abs(length(3) - 2 * length(0)) < 1e-9);
  assert.ok(Math.abs(length(5) - 2 * length(4)) < 1e-9);
});

test("a stretch cut in two keeps its ends", () => {
  assert.deepEqual(cut({ start: 20, end: 40 }, 0.45), [
    { start: 20, end: 29 },
    { start: 29, end: 40 },
  ]);
  assert.equal(rangeOf({ start: 3.7736, end: 13.2075 }), "contain 3.77% contain 13.21%");
});
