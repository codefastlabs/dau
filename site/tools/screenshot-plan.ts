// Which screenshots tools/screenshots.ts takes: pure, so a test can check the list without Chrome.

import { pagePaths, siteMap, type PagePath } from "#data/site-map";

/** Every section of the site with its page, after the sticky bar (a <header>) of the home page. */
const sections = new Map<string, PagePath>([
  ["nav", "/"],
  ...pagePaths.flatMap((path) => siteMap[path].map((id): [string, PagePath] => [id, path])),
]);

export const pageSections: readonly string[] = [...sections.keys()];

/** Each page as a whole, by a name no section has. */
const wholePages = new Map<string, PagePath>(
  pagePaths.map((path) => [`page-${path.slice(1) || "home"}`, path]),
);

export const wholePageNames: readonly string[] = [...wholePages.keys()];

export const languages = ["vi", "en"] as const;
export const widths = [1280, 390] as const;

export type Language = (typeof languages)[number];

export interface Shot {
  language: Language;
  /** A section id, or one of `wholePageNames`. */
  target: string;
  width: number;
  file: string;
  path: string;
}

export function isSection(id: string): boolean {
  return sections.has(id);
}

function pathOf(language: Language, target: string): string {
  const path = sections.get(target) ?? wholePages.get(target) ?? "/";
  if (language === "vi") return path;
  return path === "/" ? "/en" : `/en${path}`;
}

/** One shot per language, target and width. */
export function planShots(only: readonly string[] = []): Shot[] {
  const known = [...pageSections, ...wholePageNames];
  const unknown = only.filter((id) => !known.includes(id));
  if (unknown.length > 0) {
    throw new Error(`Không có mục "${unknown.join('", "')}". Các mục: ${known.join(", ")}`);
  }
  const targets = only.length > 0 ? known.filter((id) => only.includes(id)) : known;
  return languages.flatMap((language) =>
    targets.flatMap((target) =>
      widths.map((width) => ({
        language,
        target,
        width,
        file: `${language}-${target}-${width}.png`,
        path: pathOf(language, target),
      })),
    ),
  );
}
