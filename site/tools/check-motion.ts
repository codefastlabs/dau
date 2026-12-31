// Plays the reader in the built page, in headless Chrome, and checks what motion could hide: the hero's
// title must never lose a letter while its marks land, the scroll must press the right keys, and a reader
// who asks for less motion must get the whole page standing still. Run `pnpm build` first.
//
//   node tools/check-motion.ts
//
// Chrome comes from CHROME_PATH, else the standard macOS install.

import type { Page } from "puppeteer-core";
import { checker, pause, withBuiltSite } from "#tools/built-site";

const { expect, finish } = checker();

/** The titles that lose a letter while they come in, sampled every frame as a reader scrolls past them all. */
async function titlesWithGaps(page: Page): Promise<string[]> {
  return page.evaluate(async () => {
    const titles = [...document.querySelectorAll<HTMLElement>(".marks-land")];
    const gaps = new Set<string>();
    const perTitle = 150;
    const landing = 2500;
    const started = performance.now();
    let reached = 0;
    for (let now = 0; now < titles.length * perTitle + landing; now = performance.now() - started) {
      if (now >= reached * perTitle) {
        titles[reached]?.scrollIntoView({ behavior: "instant", block: "center" });
        reached += 1;
      }
      for (const title of titles) {
        for (const letter of title.querySelectorAll(".marked")) {
          const bare = Number(getComputedStyle(letter, "::before").opacity) > 0;
          const whole = getComputedStyle(letter, "::after").clipPath === "none";
          if (!bare && !whole) gaps.add(title.textContent);
        }
      }
      await new Promise(requestAnimationFrame);
    }
    return [...gaps];
  });
}

/** What each row's field shows at `percent` of the pinned scroll, and the key that is down. */
async function sceneAt(page: Page, percent: number) {
  await page.evaluate((share) => {
    const track = document.querySelector<HTMLElement>(".ways-track");
    const stage = document.querySelector<HTMLElement>(".ways-stage");
    if (!track || !stage) throw new Error("no pinned comparison");
    const bar = parseFloat(getComputedStyle(stage).top);
    const top = track.getBoundingClientRect().top + scrollY - bar;
    const length = track.offsetHeight - stage.offsetHeight;
    scrollTo({ top: top + (length * share) / 100, behavior: "instant" });
  }, percent);
  await pause(80);
  // A busy Mac paints late: the scene follows the scroll only once a frame has been drawn.
  await page.evaluate(
    () => new Promise((drawn) => requestAnimationFrame(() => requestAnimationFrame(drawn))),
  );
  return page.evaluate(() => {
    const shown = (selector: string, from: ParentNode) =>
      [...from.querySelectorAll<HTMLElement>(selector)].filter(
        (element) => getComputedStyle(element).opacity === "1",
      );
    const stage = document.querySelector(".ways-stage") ?? document;
    return {
      key: shown(".ways-lit", stage).map((lit) => lit.textContent),
      texts: shown(".ways-text", stage).map((text) => text.textContent),
    };
  });
}

await withBuiltSite(async (browser, origin) => {
  const page = await browser.newPage();
  await page.setViewport({ width: 1280, height: 800 });
  for (const home of ["/", "/en"]) {
    await page.goto(origin + home, { waitUntil: "domcontentloaded" });
    const gaps = await titlesWithGaps(page);
    expect(gaps.length === 0, `${home}: tiêu đề không mất chữ khi dấu rơi ${gaps.join(" · ")}`);
  }

  await page.goto(`${origin}/how-it-works`, { waitUntil: "networkidle0" });
  const scenes: [number, string[], string[]][] = [
    [1, [], ["", "", ""]],
    [10, ["V"], ["V", "V", "V"]],
    [36, ["e"], ["Viê", "Vi⌫ giả", "Viê"]],
    [48, ["e"], ["Viê", "Viêgõ lại", "Viê"]],
    [76, ["j"], ["Việt", "Việtgõ lại", "Việt"]],
    [100, [], ["Việt ", "Việt ", "Việt "]],
  ];
  for (const [percent, key, texts] of scenes) {
    const scene = await sceneAt(page, percent);
    expect(
      JSON.stringify(scene) === JSON.stringify({ key, texts }),
      `cuộn ${percent}%: phím [${scene.key.join()}], ba ô "${scene.texts.join('" "')}"`,
    );
  }

  // The home page's comparison: one key and one frame of each window at a time, still once paused.
  await page.goto(`${origin}/`, { waitUntil: "networkidle0" });
  const comparison = () =>
    page.evaluate(() => ({
      frames: [...document.querySelectorAll(".compare-frame")]
        .filter((frame) => getComputedStyle(frame).opacity === "1")
        .map((frame) => frame.textContent),
      running: document.querySelector("#compare")?.getAnimations({ subtree: true }).length,
    }));
  const playing = await comparison();
  expect(
    playing.frames.length === 2 && playing.frames[0] === playing.frames[1],
    `so sánh: hai cửa sổ hiện cùng một câu "${playing.frames.join('" "')}"`,
  );
  await page.click("#compare .motion-toggle");
  const paused = await comparison();
  expect(
    paused.running === 0 && paused.frames.every((text) => text === "Hôm nay trời đẹp"),
    `so sánh: tạm dừng thì đứng yên ở "${paused.frames.join('" "')}"`,
  );

  await page.emulateMediaFeatures([{ name: "prefers-reduced-motion", value: "reduce" }]);
  for (const path of ["/", "/how-it-works", "/privacy", "/guide", "/support"]) {
    await page.goto(origin + path, { waitUntil: "networkidle0" });
    const still = await page.evaluate(() => ({
      running: document.getAnimations().length,
      hidden: [...document.querySelectorAll<HTMLElement>("[data-reveal], [data-play] *, .marked")]
        .filter((element) => !element.closest(".ways-by-scroll"))
        .filter((element) => getComputedStyle(element).opacity === "0").length,
      cards: getComputedStyle(document.querySelector(".ways-in-cards") ?? document.body).display,
    }));
    expect(still.running === 0, `${path}, giảm chuyển động: không hoạt ảnh nào chạy`);
    expect(still.hidden === 0, `${path}, giảm chuyển động: không chỗ nào bị ẩn`);
    if (path === "/how-it-works")
      expect(still.cards === "grid", "giảm chuyển động: phần so sánh hiện dạng ba thẻ");
  }
});
finish("Chuyển động của trang");
