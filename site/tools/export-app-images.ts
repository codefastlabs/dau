// Exports the pictures of the Ứng dụng Dấu and Bắt đầu galleries into public/app/ from the app
// artboards in docs/canvas/src/ (docs/internal/Website.md, mục Ứng dụng Dấu và Bắt đầu). Each
// picture is the app window cropped the way the WebsiteApp and WebsiteStart artboards crop it,
// with rounded corners and no outer margin, in two sizes: <name>.png and <name>@2x.png. Run by
// hand when one of those artboards changes:
//
//   node tools/export-app-images.ts
//
// Chrome runs headless, so no window appears. Real screenshots of the English app replace the
// Vietnamese pictures by being saved under public/app/en/ with the same names and listed in
// `englishImages` (src/data/app-images.ts).
//
// Chrome comes from CHROME_PATH, else the standard macOS install.

import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import puppeteer, { type Page } from "puppeteer-core";
import { siteDir } from "#tools/text-sources";

const repoDir = join(siteDir, "..");
const artboards = join(repoDir, "docs/canvas/src");
const outDir = join(siteDir, "public/app");
const chromePath =
  process.env.CHROME_PATH ?? "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
if (!existsSync(chromePath)) {
  console.error(`Không thấy Chrome ở ${chromePath}. Đặt CHROME_PATH tới file chạy của Chrome.`);
  process.exit(1);
}
const fontsource = dirname(
  createRequire(import.meta.url).resolve("@fontsource/be-vietnam-pro/package.json"),
);

/** An app window: the clip, in CSS px, and where the window sits inside its artboard. */
interface Window {
  name: string;
  artboard: string;
  inner: [number, number];
  offset: [number, number];
  clip: [number, number];
  radius: number;
}

const settings = (name: string, artboard: string, innerHeight = 680, top = 61): Window => ({
  name,
  artboard,
  inner: [900, innerHeight],
  offset: [81, top],
  clip: [738, 558],
  radius: 15,
});
const onboarding = (name: string, artboard: string): Window => ({
  name,
  artboard,
  inner: [820, 580],
  offset: [51, 41],
  clip: [718, 498],
  radius: 15,
});

const windows: Window[] = [
  settings("settings-typing", "SettingsTyping"),
  settings("settings-smart", "SettingsSmart"),
  settings("settings-apps", "SettingsApps", 740, 91),
  {
    name: "dmg-window",
    artboard: "DmgWindow",
    inner: [900, 620],
    offset: [131, 97],
    clip: [638, 426],
    radius: 11,
  },
  onboarding("onboarding-conflict", "OnboardingConflict"),
  onboarding("onboarding-enable", "OnboardingEnable"),
  onboarding("onboarding-enable-done", "OnboardingEnableDone"),
  onboarding("onboarding", "Onboarding"),
];

const faces = [400, 500, 600, 700, 800]
  .flatMap((weight) =>
    ["latin", "latin-ext", "vietnamese"].map(
      (subset) =>
        `@font-face{font-family:"Be Vietnam Pro";font-weight:${weight};` +
        `src:url("file://${join(fontsource, "files", `be-vietnam-pro-${subset}-${weight}-normal.woff2`)}")}`,
    ),
  )
  .join("");

/** The values the SettingsTyping artboard shows before anything is clicked, and its accent colour. */
const defaults: Record<string, string> = {
  accent: "#0A64D8",
  methodName: "Telex",
  markName: "Kiểu mới",
  typed: "hoaf binhf, tieengs Vieetj",
  result: "hoà bình, tiếng Việt",
  telexCls: "sg on",
  vniCls: "sg",
  simpleCls: "sg",
  newCls: "sg on",
  oldCls: "sg",
};

function artboard(name: string) {
  const source = readFileSync(join(artboards, `${name}.dc.html`), "utf8");
  const styles = [...source.matchAll(/<style>([\s\S]*?)<\/style>/g)]
    .map((match) => match[1])
    .join("\n")
    .replace(/@import[^\n]*\n/g, "");
  const markup = (/<x-dc>([\s\S]*?)<\/x-dc>/.exec(source)?.[1] ?? "")
    .replace(/<helmet>[\s\S]*?<\/helmet>/, "")
    .replace(/ onClick="\{\{\w+\}\}"/g, "")
    .replace(/\{\{(\w+)\}\}/g, (slot, name: string) => defaults[name] ?? slot);
  return { styles, markup };
}

function pageHtml(styles: string, body: string) {
  return `<!doctype html><html lang="vi"><head><meta charset="utf-8"><style>${faces}${styles}html,body{margin:0;background:transparent}</style></head><body>${body}</body></html>`;
}

const work = mkdtempSync(join(tmpdir(), "dau-app-images-"));

/** Loads `html` from a file, because a page made with setContent may not read the font files. */
async function load(page: Page, html: string) {
  const file = join(work, "page.html");
  writeFileSync(file, html);
  await page.goto(`file://${file}`, { waitUntil: "load" });
}

async function shoot(page: Page, name: string, html: string) {
  for (const scale of [1, 2]) {
    await page.setViewport({ width: 1000, height: 800, deviceScaleFactor: scale });
    await load(page, html);
    await page.evaluate(() => document.fonts.ready);
    const clip = await page.$("#clip");
    if (!clip) throw new Error(`${name}: no #clip element`);
    const data = await clip.screenshot({ type: "png", omitBackground: true });
    writeFileSync(join(outDir, scale === 1 ? `${name}.png` : `${name}@2x.png`), data);
  }
}

mkdirSync(outDir, { recursive: true });
const browser = await puppeteer.launch({ executablePath: chromePath, headless: true });
try {
  const page = await browser.newPage();
  const written: string[] = [];

  for (const window of windows) {
    const { styles, markup } = artboard(window.artboard);
    const [innerWidth, innerHeight] = window.inner;
    const [offsetX, offsetY] = window.offset;
    const [width, height] = window.clip;
    await shoot(
      page,
      window.name,
      pageHtml(
        styles,
        `<div id="clip" style="position:relative;overflow:hidden;width:${width}px;height:${height}px;border-radius:${window.radius}px">` +
          `<div style="position:relative;margin:-${offsetY}px 0 0 -${offsetX}px;width:${innerWidth}px;height:${innerHeight}px">${markup}</div></div>`,
      ),
    );
    written.push(window.name);
  }

  // The two pictures the WebsiteStart artboard draws itself: the macOS dialog of step 4 (with
  // room around it for its shadow) and the menu bar of step 7 (the whole stage).
  const start = artboard("WebsiteStart");
  await load(page, pageHtml(start.styles, start.markup));
  const { dialog, menuBar } = await page.evaluate(() => ({
    dialog: document.querySelector(".ws-z-big")?.innerHTML ?? "",
    menuBar: document.querySelectorAll(".ws-stage")[6]?.innerHTML ?? "",
  }));
  if (!dialog || !menuBar) throw new Error("WebsiteStart.dc.html: step 4 or step 7 not found");
  await shoot(
    page,
    "system-dialog",
    pageHtml(
      "",
      `<div id="clip" style="display:inline-block;padding:48px;zoom:1.5;font-family:'Be Vietnam Pro',sans-serif"><div style="width:260px">${dialog}</div></div>`,
    ),
  );
  await shoot(
    page,
    "menu-bar",
    pageHtml(
      "",
      `<div id="clip" style="position:relative;overflow:hidden;width:880px;height:540px;background:#10285A;font-family:'Be Vietnam Pro',sans-serif">${menuBar}</div>`,
    ),
  );
  written.push("system-dialog", "menu-bar");
  console.log(`Đã xuất ${written.length} ảnh (1x và 2x) vào public/app/: ${written.join(", ")}.`);
} finally {
  await browser.close();
  rmSync(work, { recursive: true, force: true });
}
