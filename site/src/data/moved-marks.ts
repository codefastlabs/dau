// Sections that live on a page of their own, by the mark that leads to them on the home page:
// release notes and links on other sites use these addresses.

import { guidePath, howItWorksPath } from "#data/site-data";

export const movedMarks: Readonly<Record<string, string>> = {
  why: howItWorksPath,
  tests: howItWorksPath,
  start: guidePath,
  "typing-table": guidePath,
  app: guidePath,
};

/**
 * Runs in the head of the home page before first paint and sends a reader who followed such a mark
 * on to the section, in the language of the address.
 */
export const movedMarksScript =
  `(function(){var l=location,m=l.hash.slice(1),p=${JSON.stringify(movedMarks)};` +
  "if(Object.hasOwn(p,m))l.replace((/^\\/en\\/?$/.test(l.pathname)?'/en':'')+p[m]+'#'+m)})()";
