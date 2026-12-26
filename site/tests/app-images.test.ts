import assert from "node:assert/strict";
import { existsSync } from "node:fs";
import { test } from "vitest";
import { appImageSources, appPages, englishImages, startJobs, startSteps } from "#data/app-images";
import { en } from "#i18n/en";
import { vi } from "#i18n/vi";

const publicDir = new URL("../public", import.meta.url).pathname;
const images = [...appPages, ...startSteps];

test("every gallery card has a picture, in both languages", () => {
  for (const messages of [vi, en]) {
    assert.equal(messages.app.pages.length, appPages.length);
    assert.equal(messages.start.steps.length, startSteps.length);
    assert.equal(startJobs.length, startSteps.length);
  }
});

test("each picture exists at 1x and 2x for each language that shows it", () => {
  for (const locale of ["vi", "en"] as const) {
    for (const image of images) {
      const { src, srcSet } = appImageSources(image, locale);
      assert.ok(existsSync(`${publicDir}${src}`), src);
      assert.ok(existsSync(`${publicDir}${srcSet.replace(/ 2x$/, "")}`), srcSet);
    }
  }
});

test("English pictures are only listed for pictures the galleries show", () => {
  const names = new Set(images.map((image) => image.name));
  for (const name of englishImages) assert.ok(names.has(name), name);
});

test("every picture has an English version", () => {
  for (const image of images) assert.ok(englishImages.has(image.name), image.name);
});
