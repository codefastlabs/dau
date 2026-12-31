// Clicks through the way to the download in the built page, in headless Chrome, then opens the
// redirected addresses and searches for apps: a broken step here means nobody can get Dấu, and
// neither the output check nor Lighthouse presses a button.
// Run `pnpm build` first. The DMG is never fetched: its request is answered here.
//
//   node tools/check-download.ts
//
// Chrome comes from CHROME_PATH, else the standard macOS install.

import type { Browser, Page } from "puppeteer-core";
import { checker, pause, until, withBuiltSite } from "#tools/built-site";
import vercel from "#site/vercel.json" with { type: "json" };

const { expect, finish } = checker();
const { redirects } = vercel;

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

async function onMac(browser: Browser, origin: string, home: string, downloading: string) {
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

async function fromSharedLink(browser: Browser, origin: string) {
  const { page, asked, close } = await open(browser, asMac);
  await page.goto(`${origin}/downloading`, { waitUntil: "networkidle0" });
  expect(
    await until(async () => (await at(page)) === "/#download"),
    "liên kết gửi cho nhau dẫn về mục Tải về",
  );
  expect(asked.length === 0, "liên kết gửi cho nhau không tự tải");
  await close();
}

async function onPhone(browser: Browser, origin: string, refused: boolean) {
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

/** The addresses the site once gave to pages of their own lead to the section they held. */
async function fromPageAddresses(browser: Browser, origin: string) {
  const { page, close } = await open(browser, asMac);
  for (const { source, destination } of redirects) {
    await page.goto("about:blank");
    await page.goto(origin + source, { waitUntil: "load" });
    const { pathname, hash } = new URL(page.url());
    expect(pathname + hash === destination, `địa chỉ ${source} dẫn tới ${destination}`);
    const found = await page.evaluate(() => document.querySelector(location.hash) !== null);
    expect(found, `trang có mục ${hash}`);
  }
  await close();
}

/** The search answers for an app that types right, one nobody typed in, and one it does not know. */
async function searchApps(browser: Browser, origin: string) {
  const { page, close } = await open(browser, asMac);
  const answers = () =>
    page.evaluate(() => document.querySelector("#measured [aria-live]")?.textContent ?? "");
  // Typed as soon as the field is there, maybe before the page's script runs.
  await page.goto(origin, { waitUntil: "domcontentloaded" });
  await page.type("#measured input", "zalo");
  expect(await until(async () => (await answers()).includes("Gõ đúng ngay")), "tìm Zalo: gõ đúng");
  await page.reload({ waitUntil: "networkidle0" });
  await page.type("#measured input", "photoshop");
  expect(await until(async () => (await answers()).includes("Chưa có kết quả")), "tìm app lạ");
  await page.reload({ waitUntil: "networkidle0" });
  await page.evaluate(() =>
    [...document.querySelectorAll<HTMLButtonElement>("#measured button")]
      .find((button) => button.textContent === "Excel")
      ?.click(),
  );
  expect(await until(async () => (await answers()).includes("Chưa gõ thử")), "bấm Excel: chưa thử");
  await close();
}

await withBuiltSite(async (browser, origin) => {
  await onMac(browser, origin, "/", "/downloading");
  await onMac(browser, origin, "/en", "/en/downloading");
  await fromSharedLink(browser, origin);
  await onPhone(browser, origin, false);
  await onPhone(browser, origin, true);
  await fromPageAddresses(browser, origin);
  await searchApps(browser, origin);
});
finish("Đường tải về, địa chỉ trang riêng và ô tìm ứng dụng");
