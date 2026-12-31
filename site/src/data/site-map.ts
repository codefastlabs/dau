// The pages of the site and the sections each one holds, by id and in page order. The output check
// and the screenshots go by it.

export const siteMap = {
  "/": ["top", "compare", "day", "measured", "privacy", "download", "faq", "contribute"],
  "/how-it-works": ["why", "apps", "tests"],
  "/privacy": ["privacy-detail"],
  "/guide": ["start", "typing-table", "app"],
  "/support": ["support"],
  /** Reached only from a download button, so it is not in the sitemap. */
  "/downloading": [],
} as const satisfies Record<string, readonly string[]>;

export type PagePath = keyof typeof siteMap;

export const pagePaths = Object.keys(siteMap) as PagePath[];
