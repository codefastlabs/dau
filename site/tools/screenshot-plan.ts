// Which screenshots tools/screenshots.ts takes: pure, so a test can check the list without Chrome.

/** Ids of the page's sections, in page order (src/routes/{-$locale}/index.tsx). */
export const pageSections = [
  "top",
  "why",
  "features",
  "typing-table",
  "privacy",
  "measured",
  "faq",
  "download",
  "contribute",
] as const;

export const languages = ["vi", "en"] as const;
export const widths = [1280, 390] as const;
export const schemes = ["light", "dark"] as const;

export type Language = (typeof languages)[number];
export type Scheme = (typeof schemes)[number];

export interface Shot {
  language: Language;
  /** A section id, or `page` for the whole page. */
  target: string;
  width: number;
  scheme: Scheme;
  file: string;
  path: string;
}

export const wholePage = "page";

const pathOf: Record<Language, string> = { vi: "/", en: "/en" };

export function isSection(id: string): boolean {
  return (pageSections as readonly string[]).includes(id);
}

/** One shot per language, target, width and scheme; the whole page is added only without `only`. */
export function planShots(only: readonly string[] = []): Shot[] {
  const unknown = only.filter((id) => !isSection(id));
  if (unknown.length > 0) {
    throw new Error(`Không có mục "${unknown.join('", "')}". Các mục: ${pageSections.join(", ")}`);
  }
  const targets: string[] =
    only.length > 0 ? pageSections.filter((id) => only.includes(id)) : [...pageSections, wholePage];
  return languages.flatMap((language) =>
    targets.flatMap((target) =>
      widths.flatMap((width) =>
        schemes.map((scheme) => ({
          language,
          target,
          width,
          scheme,
          file: `${language}-${target}-${width}-${scheme}.png`,
          path: pathOf[language],
        })),
      ),
    ),
  );
}
