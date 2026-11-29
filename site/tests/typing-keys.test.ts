import assert from "node:assert/strict";
import { test } from "vitest";
import {
  highlights,
  keyboardRows,
  markKey,
  rowResult,
  tableKeys,
  tableWord,
  typingRows,
  type Layout,
} from "#data/typing-keys";

/** A word shows what a row's letter does when it has the same combining mark, or the letter itself (đ, a). */
function makesTheSame(letter: string, word: string): boolean {
  const marks = letter.normalize("NFD").match(/\p{M}/gu) ?? [];
  const wordMarks = word.normalize("NFD");
  return marks.length > 0 ? marks.some((mark) => wordMarks.includes(mark)) : word.includes(letter);
}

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

  test(`${layout}: each example word is typed with the keys its row shows`, () => {
    for (const row of typingRows) {
      const word = tableWord(row, layout);
      if (!word) continue;
      assert.ok(
        tableKeys(row, layout).some((keys) => word.keys.includes(keys)),
        `${row.name}: ${word.keys}`,
      );
      assert.ok(
        rowResult(row)
          .split(" ")
          .some((letter) => makesTheSame(letter, word.expected)),
        `${row.name}: ${word.expected}`,
      );
    }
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

test("only the Telex w typed alone has no VNI example word", () => {
  const without = typingRows.filter((row) => !tableWord(row, "vni")).map((row) => row.name);
  assert.deepEqual(without, ["wAlone"]);
});
