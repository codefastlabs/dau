// Exports the pictures of the Ứng dụng Dấu and Bắt đầu galleries into public/app/ from the app
// artboards in docs/canvas/src/ (docs/internal/Website.md, mục Ứng dụng Dấu và Bắt đầu). Each
// picture is the app window cropped the way the WebsiteApp and WebsiteStart artboards crop it,
// with rounded corners and no outer margin, in two sizes: <name>.png and <name>@2x.png. Run by
// hand when one of those artboards changes:
//
//   node tools/export-app-images.ts
//
// Chrome runs headless, so no window appears. The English pictures (public/app/en/, listed in
// `englishImages` in src/data/app-images.ts) are the same artboards with their Vietnamese text
// replaced by the English source of the matching String Catalog entry; text the catalogs do not
// hold (macOS system text) comes from `overrides`. Every Vietnamese-looking text it could not
// translate is printed, so nothing reaches the page untranslated by accident.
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
const outDirs = { vi: join(siteDir, "public/app"), en: join(siteDir, "public/app/en") };
type Language = keyof typeof outDirs;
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

/** One String Catalog entry that has a Vietnamese text: `pattern` matches it, `english` is the key. */
interface Entry {
  pattern: string;
  english: string;
}

const catalogFiles = [
  "Apps/Dau/Resources/Localizable.xcstrings",
  "Apps/Dau/Resources/InfoPlist.xcstrings",
  "Apps/DauInputMethod/Resources/Localizable.xcstrings",
  "Apps/DauInputMethod/Resources/InfoPlist.xcstrings",
];
const placeholder = /%(?:\d+\$)?(?:@|lld|d|ld|f)/g;

function escapeRegex(text: string) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/** Vietnamese text to English source, from every catalog; the key is the English text, except in InfoPlist where the en localization is. */
function catalogEntries(): Entry[] {
  interface Catalog {
    strings: Record<
      string,
      { localizations?: Record<string, { stringUnit?: { value: string } }> } | undefined
    >;
  }
  const entries = new Map<string, Entry>();
  for (const file of catalogFiles) {
    const catalog = JSON.parse(readFileSync(join(repoDir, file), "utf8")) as Catalog;
    const isInfoPlist = file.endsWith("InfoPlist.xcstrings");
    for (const [key, entry] of Object.entries(catalog.strings)) {
      const vi = entry?.localizations?.vi?.stringUnit?.value;
      const english = isInfoPlist ? entry?.localizations?.en?.stringUnit?.value : key;
      if (!vi || !english || !/\p{L}/u.test(vi.replace(placeholder, ""))) continue;
      const pattern = vi.split(placeholder).map(escapeRegex).join("(.+?)");
      entries.set(vi, { pattern: `^${pattern}$`, english });
    }
  }
  const literal = (vi: string) => vi.replace(placeholder, "").length;
  return [...entries.entries()]
    .sort(([a], [b]) => literal(b) - literal(a))
    .map(([, entry]) => entry);
}

/**
 * Text no catalog entry matches exactly: macOS system text (docs/internal/research/InputMethodInstall.md,
 * section 2.1), the pieces of sentences the artboards split around a styled key (the English is the
 * matching catalog key cut at the same place), and artboard wording that differs from the app's.
 */
const overrides: Record<string, string> = {
  "Cho phép “Dấu” bật “Dấu”?": "Allow “Dấu” to enable “Dấu”?",
  "Cho phép": "Allow",
  "Không cho phép": "Don’t Allow",
  "Nhà phát triển của nguồn đầu vào sẽ có thể truy cập mọi thứ bạn nhập với nguồn đầu vào này. Dữ liệu này có thể bao gồm thông tin nhạy cảm như số thẻ tín dụng hoặc địa chỉ nhà của bạn.":
    "The developer of the input source will be able to access anything you type with this input source. This could include sensitive information such as your credit card number or home address.",
  "Tìm trong cài đặt": "Search",
  "Th 2 8:00": "Mon 8:00",
  "System Settings sẽ đóng rồi mở lại và hỏi bạn có cho Dấu bật không. Bấm":
    "System Settings will quit, reopen, and ask whether to turn on Dấu. Click",
  "Chọn Dấu trên menu nguồn đầu vào hoặc nhấn": "Choose Dấu from the Input menu, or press",
  "để chuyển giữa Dấu và “U.S.”": "to switch between Dấu and “U.S.”",
  "Cửa sổ Finder của ảnh đĩa Dấu: biểu tượng Dấu bên trái, mũi tên, thư mục Applications bên phải":
    "The Finder window of the Dấu disk image: the Dấu icon on the left, an arrow, the Applications folder on the right",
  "Hộp thoại thật của macOS 27.2, thu nhỏ khoảng 0,75 lần (đo 04/11/2026: sheet 260 pt, không biểu tượng, chữ canh trái, thân bài hiện đủ, Don’t Allow xám trái, Allow xanh phải)":
    "The real macOS 27.2 dialog, scaled to about 0.75 (measured 04/11/2026: 260 pt sheet, no icon, left-aligned text, full body, Don’t Allow grey on the left, Allow blue on the right)",
};

/** Vietnamese on purpose in the English pictures: typed samples, the version and other apps' text. */
const keepVietnamese = new Set<string>([
  "Dấu 0.1.0 (6520)",
  "hoaf binhf, tieengs Vieetj",
  "hoà bình, tiếng Việt",
  "việt",
  "học",
  "Tôi yêu tiếng Việt",
]);

const work = mkdtempSync(join(tmpdir(), "dau-app-images-"));

/** Loads `html` from a file, because a page made with setContent may not read the font files. */
async function load(page: Page, html: string) {
  const file = join(work, "page.html");
  writeFileSync(file, html);
  await page.goto(`file://${file}`, { waitUntil: "load" });
}

const untranslated = new Map<string, Set<string>>();

/** Replaces the Vietnamese text of the page by English, and returns the texts it left. */
async function translate(page: Page, entries: Entry[]) {
  return page.evaluate(
    (entries, overrides, keep) => {
      const compiled = entries.map((entry) => ({
        regex: new RegExp(entry.pattern),
        source: entry.english,
      }));
      const english = (text: string): string | undefined => {
        const trimmed = text.trim();
        if (keep.includes(trimmed)) return trimmed;
        const override = overrides[trimmed];
        if (override !== undefined) return override;
        for (const { regex, source } of compiled) {
          const match = regex.exec(trimmed);
          if (!match) continue;
          let index = 0;
          return source.replace(/%(?:(\d+)\$)?(?:@|lld|d|ld|f)/g, (_, position) => {
            const captured = match[position ? Number(position) : ++index] ?? "";
            return english(captured) ?? captured;
          });
        }
        return undefined;
      };
      const left: string[] = [];
      const visit = (value: string, set: (text: string) => void, report = false) => {
        const translated = english(value);
        if (translated !== undefined) set(value.replace(value.trim(), translated));
        else if (
          report &&
          /[ăâêôơưđ]|[\u0300-\u0323]/i.test(value.replaceAll("Dấu", "").normalize("NFD"))
        )
          left.push(value.trim());
      };
      const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
      for (let node = walker.nextNode(); node; node = walker.nextNode()) {
        if (node.parentElement?.closest("style, script")) continue;
        const text = node as Text;
        visit(text.data, (value) => (text.data = value), true);
      }
      for (const element of document.querySelectorAll("*")) {
        for (const name of ["aria-label", "placeholder", "title"]) {
          const value = element.getAttribute(name);
          if (value) visit(value, (text) => element.setAttribute(name, text));
        }
      }
      document.documentElement.lang = "en";
      return left;
    },
    entries,
    overrides,
    [...keepVietnamese],
  );
}

async function shoot(page: Page, name: string, html: string, language: Language) {
  for (const scale of [1, 2]) {
    await page.setViewport({ width: 1000, height: 800, deviceScaleFactor: scale });
    await load(page, html);
    if (language === "en") {
      const left = await translate(page, entries);
      const known = untranslated.get(name) ?? new Set<string>();
      for (const text of left) known.add(text);
      untranslated.set(name, known);
    }
    await page.evaluate(() => document.fonts.ready);
    const clip = await page.$("#clip");
    if (!clip) throw new Error(`${name}: no #clip element`);
    const data = await clip.screenshot({ type: "png", omitBackground: true });
    writeFileSync(join(outDirs[language], scale === 1 ? `${name}.png` : `${name}@2x.png`), data);
  }
}

const entries = catalogEntries();

for (const dir of Object.values(outDirs)) mkdirSync(dir, { recursive: true });
const browser = await puppeteer.launch({ executablePath: chromePath, headless: true });
try {
  const page = await browser.newPage();
  for (const language of ["vi", "en"] as const) {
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
        language,
      );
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
      language,
    );
    await shoot(
      page,
      "menu-bar",
      pageHtml(
        "",
        `<div id="clip" style="position:relative;overflow:hidden;width:880px;height:540px;background:#10285A;font-family:'Be Vietnam Pro',sans-serif">${menuBar}</div>`,
      ),
      language,
    );
  }
  const names = [...windows.map((window) => window.name), "system-dialog", "menu-bar"];
  console.log(
    `Đã xuất ${names.length} ảnh (1x và 2x) vào public/app/ và public/app/en/: ${names.join(", ")}.`,
  );
  for (const [name, texts] of untranslated) {
    for (const text of texts) console.log(`Chưa dịch (${name}): ${text}`);
  }
} finally {
  await browser.close();
  rmSync(work, { recursive: true, force: true });
}
