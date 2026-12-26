import assert from "node:assert/strict";
import { renderToStaticMarkup } from "react-dom/server";
import { test } from "vitest";
import { countMarks, markedLetter, MarkedText } from "#components/MarkedText";
import { vi } from "#i18n/vi";

test("each kind of mark is told by where it sits around the bare letter", () => {
  const places = Object.fromEntries(
    [..."ấãạộớợđĐỨ"].map((letter) => [letter, markedLetter(letter)]),
  );
  assert.deepEqual(places, {
    ấ: { base: "a", place: "above" },
    ã: { base: "a", place: "above" },
    ạ: { base: "a", place: "below" },
    ộ: { base: "o", place: "around" },
    ớ: { base: "o", place: "horn" },
    ợ: { base: "o", place: "horn-below" },
    đ: { base: "d", place: "bar" },
    Đ: { base: "D", place: "bar" },
    Ứ: { base: "U", place: "horn" },
  });
});

test("a letter without marks, a space and a sign have nothing to land", () => {
  for (const letter of [..."aZ ,.?1"]) assert.equal(markedLetter(letter), undefined);
});

test("only the mark a key adds lands when the letter already has another", () => {
  assert.deepEqual(markedLetter("ệ", "ê"), { base: "ê", place: "below" });
  assert.deepEqual(markedLetter("ê", "e"), { base: "e", place: "above" });
});

test("the text of a title stays the same, letter by letter", () => {
  for (const text of [vi.hero.title, vi.hero.titleSecond, vi.why.title, vi.download.titleTail]) {
    const markup = renderToStaticMarkup(<MarkedText text={text} />);
    assert.equal(markup.replaceAll(/<[^>]+>/g, "").replaceAll("&nbsp;", "\u00a0"), text);
    assert.equal(markup.match(/class="marked"/g)?.length, countMarks(text));
  }
});

test("the second half of a title continues the order of the first", () => {
  const markup = renderToStaticMarkup(<MarkedText text="gõ đúng" from={4} />);
  assert.deepEqual(
    [...markup.matchAll(/--order:(\d+)/g)].map((match) => match[1]),
    ["4", "5", "6"],
  );
});
