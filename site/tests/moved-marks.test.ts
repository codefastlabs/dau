import assert from "node:assert/strict";
import { runInNewContext } from "node:vm";
import { test } from "vitest";
import { movedMarks, movedMarksScript } from "#data/moved-marks";
import { siteMap, type PagePath } from "#data/site-map";

/** Where the script sends a reader who arrives at `pathname` + `hash`, or undefined when they stay. */
function destination(pathname: string, hash: string): string | undefined {
  let target: string | undefined;
  runInNewContext(movedMarksScript, {
    location: { pathname, hash, replace: (to: string) => (target = to) },
  });
  return target;
}

test("a mark whose section moved leads to it, in the language of the address", () => {
  assert.equal(destination("/", "#typing-table"), "/guide#typing-table");
  assert.equal(destination("/en", "#why"), "/en/how-it-works#why");
});

test("marks of the home page and unknown ones stay", () => {
  for (const hash of ["", ...siteMap["/"].map((id) => `#${id}`), "#homebrew", "#toString"])
    assert.equal(destination("/", hash), undefined, hash);
});

test("every moved mark is a section of the page it leads to", () => {
  for (const [mark, path] of Object.entries(movedMarks))
    assert.ok((siteMap[path as PagePath] as readonly string[]).includes(mark), mark);
});
