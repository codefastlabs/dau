/** Addresses the page links to or is served from. */
export const siteOrigin = "https://dau.codefastlabs.com";
export const siteHostname = new URL(siteOrigin).hostname;
export const repositoryUrl = "https://github.com/codefastlabs/dau";
export const releasesUrl = `${repositoryUrl}/releases`;
export const issuesUrl = `${repositoryUrl}/issues`;
/** The form for an app that types wrong text (.github/ISSUE_TEMPLATE/typing-problem.yml). */
export const reportTypingUrl = `${issuesUrl}/new?template=typing-problem.yml`;
export const compatibilityListUrl = `${repositoryUrl}/blob/main/docs/internal/Compatibility.md`;
export const sponsorsUrl = "https://github.com/sponsors/codefastlabs";
/** D6 (Phát hành). */
export const homebrewCommand = "brew install --cask codefastlabs/tap/dau";
