// The built page in headless Chrome, for the checks that act as a reader: check-download.ts and
// check-motion.ts. Serves site/dist as Vercel does and leaves nothing running.

import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import { join } from "node:path";
import puppeteer, { type Browser } from "puppeteer-core";
import { siteDir } from "#tools/text-sources";

const chromePath =
  process.env.CHROME_PATH ?? "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";

export const pause = (ms: number) => new Promise((done) => setTimeout(done, ms));

/** Asks `check` again for three seconds; false when it never held. */
export async function until(check: () => Promise<boolean> | boolean): Promise<boolean> {
  for (let attempt = 0; attempt < 60; attempt++) {
    if (await check()) return true;
    await pause(50);
  }
  return false;
}

/** Prints one line per expectation; `finish` ends the process with 1 when any failed. */
export function checker() {
  const failures: string[] = [];
  return {
    expect(ok: boolean, what: string) {
      console.log(`  ${ok ? "đạt " : "SAI "} ${what}`);
      if (!ok) failures.push(what);
    },
    finish(subject: string) {
      if (failures.length > 0) {
        console.error(`${subject} hỏng ở ${failures.length} chỗ.`);
        process.exit(1);
      }
      console.log(`${subject}: đúng.`);
    },
  };
}

/** Runs `use` with a browser and the address of the served build. */
export async function withBuiltSite(use: (browser: Browser, origin: string) => Promise<void>) {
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
  try {
    await until(() =>
      fetch(origin).then(
        () => true,
        () => false,
      ),
    );
    const browser = await puppeteer.launch({ executablePath: chromePath, headless: true });
    try {
      await use(browser, origin);
    } finally {
      await browser.close();
    }
  } finally {
    // The child keeps this process alive until it is gone.
    stopServer();
  }
}
