// Lighthouse CI in both colour schemes (docs/internal/research/WebsiteStack.md, section 5): the page
// follows the system setting (D45), so lighthouserc.json runs once with Chrome forced to light and
// once forced to dark, each with its own reports and the same assertions. Run `pnpm build` first.
//
//   node tools/lighthouse.ts [light|dark]      default: both, light first

import { spawnSync } from "node:child_process";
import { rmSync } from "node:fs";

// Blink's preferredColorScheme setting, measured on Chrome 158 headless: 0 gives `prefers-color-scheme: dark`
// and 1 gives light. It does not depend on the machine's own setting.
const blinkSchemes = { light: 1, dark: 0 } as const;
type Scheme = keyof typeof blinkSchemes;

function isScheme(name: string): name is Scheme {
  return name in blinkSchemes;
}

const requested = process.argv[2];
if (requested !== undefined && !isScheme(requested)) {
  console.error("Cách dùng: node tools/lighthouse.ts [light|dark]");
  process.exit(2);
}
const schemes: Scheme[] = requested === undefined ? ["light", "dark"] : [requested as Scheme];

let failed = false;
for (const scheme of schemes) {
  console.log(`\nLighthouse CI, chế độ ${scheme === "light" ? "sáng" : "tối"}`);
  // Reports of an earlier run would be counted with this one.
  rmSync(`lighthouse-reports/${scheme}`, { recursive: true, force: true });
  const run = spawnSync(
    "pnpm",
    [
      "exec",
      "lhci",
      "autorun",
      `--collect.settings.chromeFlags=--blink-settings=preferredColorScheme=${blinkSchemes[scheme]}`,
      `--upload.outputDir=./lighthouse-reports/${scheme}`,
    ],
    { stdio: "inherit" },
  );
  if (run.status !== 0) failed = true;
}
process.exit(failed ? 1 : 0);
