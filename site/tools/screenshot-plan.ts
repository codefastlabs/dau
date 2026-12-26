// Which screenshots tools/screenshots.ts takes: pure, so a test can check the list without Chrome.

/** Ids of the page's sections, in page order (src/routes/{-$locale}/index.tsx). */
export const pageSections = [
  "nav",
  "top",
  "day",
  "measured",
  "app",
  "privacy",
  "start",
  "download",
  "typing-table",
  "why",
  "tests",
  "faq",
  "contribute",
] as const;

export const languages = ["vi", "en"] as const;
export const widths = [1280, 390] as const;

export type Language = (typeof languages)[number];

export interface Shot {
  language: Language;
  /** A section id, or `page` for the whole page. */
  target: string;
  width: number;
  file: string;
  path: string;
}

export const wholePage = "page";

const pathOf: Record<Language, string> = { vi: "/", en: "/en" };

export function isSection(id: string): boolean {
  return (pageSections as readonly string[]).includes(id);
}

/** One shot per language, target and width; the whole page is added only without `only`. */
export function planShots(only: readonly string[] = []): Shot[] {
  const unknown = only.filter((id) => !isSection(id));
  if (unknown.length > 0) {
    throw new Error(`Không có mục "${unknown.join('", "')}". Các mục: ${pageSections.join(", ")}`);
  }
  const targets: string[] =
    only.length > 0 ? pageSections.filter((id) => only.includes(id)) : [...pageSections, wholePage];
  return languages.flatMap((language) =>
    targets.flatMap((target) =>
      widths.map((width) => ({
        language,
        target,
        width,
        file: `${language}-${target}-${width}.png`,
        path: pathOf[language],
      })),
    ),
  );
}
