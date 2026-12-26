// Clicks through the way to the download in the built page, in headless Chrome: a broken step here
// means nobody can get Dấu, and neither the output check nor Lighthouse presses a button.
// Run `pnpm build` first. The DMG is never fetched: its request is answered here.
//
//   node tools/check-download.ts
//
// Chrome comes from CHROME_PATH, else the standard macOS install.

import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import { join } from "node:path";
import puppeteer, { type Browser, type Page } from "puppeteer-core";
import { siteDir } from "#tools/text-sources";

const chromePath =
  process.env.CHROME_PATH ?? "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
if (!existsSync(join(siteDir, "dist/client/index.html")) || !existsSync(chromePath)) {
  console.error("Cần site/dist (chạy `pnpm build`) và Chrome (đặt CHROME_PATH nếu ở chỗ khác).");
  process.exit(1);
}

const port = 4700 + (process.pid % 200);
const origin = `http://127.0.0.1:${port}`;
const server = spawn("node", ["tools/serve-dist.ts", String(port)], {
  cwd: siteDir,
  stdio: "ignore",
});
const stopServer = () => server.kill();
process.on("exit", stopServer);
for (const signal of ["SIGINT", "SIGTERM"] as const) process.on(signal, () => process.exit(130));

const failures: string[] = [];
const expect = (ok: boolean, what: string) => {
  console.log(`  ${ok ? "đạt " : "SAI "} ${what}`);
  if (!ok) failures.push(what);
};

const pause = (ms: number) => new Promise((done) => setTimeout(done, ms));

async function until(check: () => Promise<boolean> | boolean): Promise<boolean> {
  for (let attempt = 0; attempt < 60; attempt++) {
    if (await check()) return true;
    await pause(50);
  }
  return false;
}

/** A page that answers the DMG itself and counts how often it was asked for. */
async function open(browser: Browser, setUp?: (page: Page) => Promise<void>) {
  const context = await browser.createBrowserContext();
  const page = await context.newPage();
  await page.setViewport({ width: 1280, height: 800 });
  const asked: string[] = [];
  await page.setRequestInterception(true);
  page.on("request", (request) => {
    if (!request.url().endsWith(".dmg")) return void request.continue();
    asked.push(request.url());
    return void request.respond({
      status: 200,
      contentType: "application/octet-stream",
      headers: { "Content-Disposition": "attachment; filename=dau.dmg" },
      body: "test",
    });
  });
  const session = await page.createCDPSession();
  await session.send("Browser.setDownloadBehavior", {
    behavior: "deny",
    browserContextId: context.id,
  });
  await setUp?.(page);
  return { page, asked, close: () => context.close() };
}

/** What the page tells a Mac by (src/components/platform.ts), as the check also runs on Linux. */
const asMac = (page: Page) =>
  page.setUserAgent({
    userAgentMetadata: {
      platform: "macOS",
      platformVersion: "27.3.0",
      architecture: "arm",
      model: "",
      mobile: false,
    },
  });

const at = (page: Page) => page.evaluate(() => location.pathname + location.hash);

async function onMac(browser: Browser, home: string, downloading: string) {
  const { page, asked, close } = await open(browser, asMac);
  await page.goto(origin + home, { waitUntil: "networkidle0" });
  await page.click('#top a[href$="/downloading#start"]');
  expect(await until(() => asked.length === 1), `${home}: bấm nút thì tải đúng một lần`);
  expect(
    await until(async () => (await at(page)) === downloading),
    `${home}: ở lại ${downloading}`,
  );
  await page.reload({ waitUntil: "networkidle0" });
  await pause(200);
  expect(asked.length === 1, `${downloading}: nạp lại trang thì không tải lần nữa`);
  await page.click('main a[href$=".dmg"]');
  expect(await until(() => asked.length === 2), `${downloading}: "Tải lại" tải lần nữa`);
  await page.click("header a[hreflang]");
  await until(async () => (await at(page)) !== downloading);
  expect((await at(page)).endsWith("/downloading"), "đổi ngôn ngữ vẫn ở trang này");
  expect(asked.length === 2, "đổi ngôn ngữ không tải lại");
  await close();
}

async function fromSharedLink(browser: Browser) {
  const { page, asked, close } = await open(browser, asMac);
  await page.goto(`${origin}/downloading`, { waitUntil: "networkidle0" });
  expect(
    await until(async () => (await at(page)) === "/#download"),
    "liên kết gửi cho nhau dẫn về mục Tải về",
  );
  expect(asked.length === 0, "liên kết gửi cho nhau không tự tải");
  await close();
}

async function onPhone(browser: Browser, refused: boolean) {
  const { page, asked, close } = await open(browser, async (phone) => {
    await phone.emulate({
      viewport: { width: 390, height: 844, hasTouch: true, isMobile: true },
      userAgent:
        "Mozilla/5.0 (iPhone; CPU iPhone OS 27_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.0 Mobile/15E148 Safari/604.1",
    });
    await phone.evaluateOnNewDocument((refuse: boolean) => {
      const seen = window as unknown as { shared?: ShareData; copied?: string };
      Object.defineProperty(navigator, "userAgentData", { value: undefined });
      Object.defineProperty(navigator, "share", {
        value: async (data: ShareData) => {
          seen.shared = data;
          if (refuse) throw new DOMException("refused", "NotAllowedError");
        },
      });
      Object.defineProperty(navigator, "clipboard", {
        value: { writeText: async (text: string) => void (seen.copied = text) },
      });
    }, refused);
  });
  await page.goto(`${origin}/`, { waitUntil: "networkidle0" });
  const shown = await page.evaluate(() =>
    [...document.querySelectorAll<HTMLElement>("#top a, #top button")]
      .filter((element) => element.checkVisibility())
      .map((element) => element.textContent?.trim() ?? ""),
  );
  expect(!shown.some((text) => text.includes("Tải về")), "điện thoại: không mời tải");
  await page.evaluate(() => {
    const button = [...document.querySelectorAll<HTMLButtonElement>("#top button")].find(
      (element) => element.checkVisibility() && !element.classList.contains("motion-toggle"),
    );
    button?.click();
  });
  const seen = () =>
    page.evaluate(() => {
      const { shared, copied } = window as unknown as { shared?: ShareData; copied?: string };
      return { url: shared?.url, copied };
    });
  await until(async () => (await seen()).url !== undefined);
  const { url, copied } = await seen();
  expect(url === "https://dau.codefastlabs.com/", "điện thoại: gửi đúng địa chỉ trang");
  if (refused) expect(copied === url, "điện thoại: không gửi được thì sao chép liên kết");
  else expect(copied === undefined, "điện thoại: gửi được thì không sao chép");
  expect(asked.length === 0, "điện thoại: không tải tệp");
  await close();
}

try {
  await until(() =>
    fetch(origin).then(
      () => true,
      () => false,
    ),
  );
  const browser = await puppeteer.launch({ executablePath: chromePath, headless: true });
  try {
    await onMac(browser, "/", "/downloading");
    await onMac(browser, "/en", "/en/downloading");
    await fromSharedLink(browser);
    await onPhone(browser, false);
    await onPhone(browser, true);
  } finally {
    await browser.close();
  }
} finally {
  // The child keeps this process alive until it is gone.
  stopServer();
}
if (failures.length > 0) {
  console.error(`Đường tải về hỏng ở ${failures.length} chỗ.`);
  process.exit(1);
}
console.log("Đường tải về đúng trên máy Mac và điện thoại.");
