import assert from "node:assert/strict";
import { test } from "vitest";
import {
  highlights,
  keyboardRows,
  legendChips,
  markKey,
  tableKeys,
  typingRows,
  type Layout,
} from "#data/typing-keys";

const layouts: Layout[] = ["telex", "vni"];

for (const layout of layouts) {
  test(`${layout}: the lit keys are the mark keys of the table rows`, () => {
    const fromTable = new Set(
      typingRows.flatMap((row) => tableKeys(row, layout)).map((keys) => markKey(keys)),
    );
    const lit = new Set(highlights(layout).map((light) => light.key));
    assert.deepEqual([...lit].sort(), [...fromTable].sort());
  });

  test(`${layout}: every lit key is drawn on the keyboard`, () => {
    const drawn = new Set(keyboardRows.flat().map((cap) => cap.label));
    for (const light of highlights(layout)) assert.ok(drawn.has(light.key), light.key);
  });

  test(`${layout}: every lit key has a legend chip`, () => {
    const chips = new Set(legendChips(layout).map((chip) => markKey(chip.key)));
    for (const light of highlights(layout)) assert.ok(chips.has(light.key), light.key);
  });
}

test("telex lights the tone keys, the mark keys and z", () => {
  const roles = (role: string) =>
    highlights("telex")
      .filter((light) => light.role === role)
      .map((light) => light.key)
      .sort();
  assert.deepEqual(roles("tone"), ["f", "j", "r", "s", "x"]);
  assert.deepEqual(roles("mark"), ["a", "d", "e", "o", "w"]);
  assert.deepEqual(roles("remove"), ["z"]);
});

test("vni lights digits 1 to 5, 6 to 9 and 0", () => {
  const keys = highlights("vni").map((light) => light.key);
  assert.deepEqual(keys.sort(), ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]);
});
