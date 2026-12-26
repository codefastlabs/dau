// Which screenshots tools/screenshots.ts takes: pure, so a test can check the list without Chrome.

/** Ids of the home page's sections, in page order (src/routes/{-$locale}/index.tsx). */
export const pageSections = [
  "nav",
  "top",
  "day",
  "why",
  "measured",
  "tests",
  "privacy",
  "download",
  "start",
  "typing-table",
  "app",
  "faq",
  "contribute",
] as const;

/** The other pages, by the name of their route; each is shot whole. */
export const otherPages = ["downloading"] as const;

export const languages = ["vi", "en"] as const;
export const widths = [1280, 390] as const;

export type Language = (typeof languages)[number];

export interface Shot {
  language: Language;
  /** A section id, one of `otherPages`, or `page` for the whole home page. */
  target: string;
  width: number;
  file: string;
  path: string;
}

export const wholePage = "page";

const home: Record<Language, string> = { vi: "/", en: "/en" };

export function isSection(id: string): boolean {
  return (pageSections as readonly string[]).includes(id);
}

export function isOtherPage(target: string): boolean {
  return (otherPages as readonly string[]).includes(target);
}

function pathOf(language: Language, target: string): string {
  if (!isOtherPage(target)) return home[language];
  return language === "vi" ? `/${target}` : `/en/${target}`;
}

/** One shot per language, target and width; the whole home page is added only without `only`. */
export function planShots(only: readonly string[] = []): Shot[] {
  const known: string[] = [...pageSections, ...otherPages];
  const unknown = only.filter((id) => !known.includes(id));
  if (unknown.length > 0) {
    throw new Error(`Không có mục "${unknown.join('", "')}". Các mục: ${known.join(", ")}`);
  }
  const targets: string[] =
    only.length > 0 ? known.filter((id) => only.includes(id)) : [...known, wholePage];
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
