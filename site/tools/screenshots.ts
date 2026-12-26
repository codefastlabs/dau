// Screenshots of the built page to compare with its artboards (D9): every section with
// an id, in both languages, at desktop and phone width, plus the whole pages.
// Run `pnpm build` first; Chrome runs headless, so no window appears. Images go to
// <repo>/build/site-screenshots/ (git ignores build/; the repo keeps no screenshots).
//
//   node tools/screenshots.ts [--section <id>]... [--out <dir>]
//
// Chrome comes from CHROME_PATH, else the standard macOS install.

import { existsSync, mkdirSync, rmSync } from "node:fs";
import { spawn } from "node:child_process";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";
import puppeteer from "puppeteer-core";
import { isOtherPage, planShots, wholePage } from "#tools/screenshot-plan";
import { siteDir } from "#tools/text-sources";

const { values } = parseArgs({
  options: { section: { type: "string", multiple: true }, out: { type: "string" } },
});
const outDir = resolve(values.out ?? join(siteDir, "../build/site-screenshots"));
const shots = (() => {
  try {
    return planShots(values.section);
  } catch (error) {
    console.error((error as Error).message);
    process.exit(2);
  }
})();

if (!existsSync(join(siteDir, "dist/client/index.html"))) {
  console.error("Chưa có site/dist: chạy `pnpm build` trước.");
  process.exit(1);
}
const chromePath =
  process.env.CHROME_PATH ?? "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
if (!existsSync(chromePath)) {
  console.error(`Không thấy Chrome ở ${chromePath}. Đặt CHROME_PATH tới file chạy của Chrome.`);
  process.exit(1);
}

const port = 4180 + (process.pid % 500);
const server = spawn("node", ["tools/serve-dist.ts", String(port)], {
  cwd: siteDir,
  stdio: "ignore",
});
const stopServer = () => server.kill();
process.on("exit", stopServer);
for (const signal of ["SIGINT", "SIGTERM"] as const) {
  process.on(signal, () => process.exit(130));
}

async function waitForServer() {
  for (let attempt = 0; attempt < 50; attempt++) {
    try {
      await fetch(`http://127.0.0.1:${port}/`);
      return;
    } catch {
      await new Promise((done) => setTimeout(done, 100));
    }
  }
  throw new Error("Server tĩnh không lên.");
}

rmSync(outDir, { recursive: true, force: true });
mkdirSync(outDir, { recursive: true });

try {
  await waitForServer();
  const browser = await puppeteer.launch({ executablePath: chromePath, headless: true });
  try {
    const context = await browser.createBrowserContext();
    for (const width of [1280, 390]) {
      const group = shots.filter((shot) => shot.width === width);
      for (const path of new Set(group.map((shot) => shot.path))) {
        const page = await context.newPage();
        await page.setViewport({ width, height: 900, deviceScaleFactor: 1 });
        await page.emulateMediaFeatures([{ name: "prefers-reduced-motion", value: "reduce" }]);
        const origin = `http://127.0.0.1:${port}`;
        // The downloading page sends a reader away who does not come from the site.
        await page.goto(origin + path, { waitUntil: "networkidle0", referer: `${origin}/` });
        await page.evaluate(() => document.fonts.ready);
        for (const shot of group.filter((candidate) => candidate.path === path)) {
          const file = join(outDir, shot.file);
          if (shot.target === wholePage || isOtherPage(shot.target)) {
            await page.screenshot({ path: file, fullPage: true });
            continue;
          }
          const box = await page.evaluate(async (id) => {
            const element = document.getElementById(id);
            if (element === null) return null;
            // Headless Chrome leaves pictures far below the viewport undecoded in the shot.
            element.scrollIntoView();
            await Promise.all(
              [...element.querySelectorAll("img")]
                .filter((image) => image.loading !== "lazy")
                .map((image) => image.decode().catch(() => {})),
            );
            scrollTo(0, 0);
            const { x, y, width, height } = element.getBoundingClientRect();
            return { x, y: y + scrollY, width, height };
          }, shot.target);
          if (box === null) throw new Error(`Trang không có mục #${shot.target} (${shot.file}).`);
          await page.screenshot({ path: file, clip: box, captureBeyondViewport: true });
        }
        await page.close();
      }
    }
    await context.close();
  } finally {
    await browser.close();
  }
  console.log(`Đã chụp ${shots.length} ảnh vào ${outDir}:`);
  for (const shot of shots) console.log(`  ${shot.file}`);
} finally {
  stopServer();
}
