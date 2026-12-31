import assert from "node:assert/strict";
import { test } from "vitest";
import aliases from "#data/app-aliases.json" with { type: "json" };
import { findApps } from "#data/app-search";
import { compatibilityCounts, searchableApps, untestedApps } from "#data/site-data";

const apps = searchableApps("vi");
const found = (query: string) => findApps(apps, query).map(({ name, result }) => [name, result]);

test("every measured and untested app can be found, once", () => {
  const { verified, underlined } = compatibilityCounts;
  assert.equal(apps.length, verified + underlined + untestedApps.length);
  assert.equal(new Set(apps.map(({ name }) => name)).size, apps.length);
});

test("marks, case and spaces around the query do not matter", () => {
  assert.deepEqual(found(" LOI NHAC "), [["Lời nhắc", "right"]]);
  assert.deepEqual(found("lời nhắc"), [["Lời nhắc", "right"]]);
});

test("an app is found by the names readers know it by", () => {
  assert.deepEqual(found("vs code"), [["Visual Studio Code", "right"]]);
  assert.deepEqual(found("calendar"), [["Lịch", "right"]]);
  assert.deepEqual(found("microsoft word"), [
    ["Word trên web", "right"],
    ["Word cài trên máy", "untested"],
  ]);
});

test("a web page that needs underlining says it is set for the browser", () => {
  assert.deepEqual(found("google docs"), [["Google Docs", "underlineInBrowser"]]);
});

test("names that start with the query come first, four at most", () => {
  assert.equal(found("zed")[0]?.[0], "Zed");
  assert.equal(found("e").length, 4);
});

test("no query and an unknown app find nothing", () => {
  assert.deepEqual(found("  "), []);
  assert.deepEqual(found("photoshop"), []);
});

test("every alias belongs to an app of the lists", () => {
  const known = new Set(searchableApps("en").flatMap(({ aliases: names }) => names));
  for (const name of Object.keys(aliases)) assert.ok(known.has(name), name);
});
