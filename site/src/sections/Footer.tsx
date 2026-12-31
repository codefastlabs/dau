import { AppIcon } from "#components/AppIcon";
import { issuesUrl, releasesUrl, repositoryUrl } from "#links";
import type { SectionProps } from "#sections/context";

const link = "text-cream no-underline";

/**
 * Footer on Charcoal: outlined logo and links (D39 asks for "Ủng hộ dự án" here). `home` is the
 * home page's path on every other page.
 */
export function Footer({ messages, home = "" }: SectionProps & { home?: string }) {
  const t = messages.footer;
  return (
    <footer className="bg-than text-cream/75">
      <div className="mx-auto box-content flex max-w-[1120px] flex-wrap items-start gap-x-12 gap-y-6 px-6 py-12 text-sm">
        <div className="flex flex-[1_1_260px] flex-col gap-3">
          <span className="flex items-center gap-2.5 text-xl font-extrabold text-cream">
            <AppIcon size={32} outlined />
            Dấu
          </span>
          <span>{t.tagline}</span>
        </div>
        <nav aria-label={t.label} className="flex flex-wrap gap-x-7 gap-y-3">
          <a href={repositoryUrl} className={link}>
            {t.source}
          </a>
          <a href={issuesUrl} className={link}>
            {t.issues}
          </a>
          <a href={releasesUrl} className={link}>
            {t.history}
          </a>
          <a href={`${home}#uninstall`} className={link}>
            {t.uninstall}
          </a>
          <a href={`${home}#contribute`} className={link}>
            {t.donate}
          </a>
        </nav>
      </div>
    </footer>
  );
}
