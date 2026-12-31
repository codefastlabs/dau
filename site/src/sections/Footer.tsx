import { AppIcon } from "#components/AppIcon";
import { guidePath, howItWorksPath, privacyPath, supportPath } from "#data/site-data";
import { localizedPath } from "#i18n/locale";
import { issuesUrl, releasesUrl, repositoryUrl } from "#links";
import type { SectionProps } from "#sections/context";

const link = "text-cream no-underline";

/** Footer on Charcoal: outlined logo and links to every page (D39 asks for "Ủng hộ dự án" here). */
export function Footer({ locale, messages }: SectionProps) {
  const to = (path: string) => localizedPath(path, locale);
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
          <a href={to(howItWorksPath)} className={link}>
            {t.howItWorks}
          </a>
          <a href={to(guidePath)} className={link}>
            {t.guide}
          </a>
          <a href={to(privacyPath)} className={link}>
            {t.privacy}
          </a>
          <a href={repositoryUrl} className={link}>
            {t.source}
          </a>
          <a href={issuesUrl} className={link}>
            {t.issues}
          </a>
          <a href={releasesUrl} className={link}>
            {t.history}
          </a>
          <a href={`${to("/")}#uninstall`} className={link}>
            {t.uninstall}
          </a>
          <a href={to(supportPath)} className={link}>
            {t.donate}
          </a>
        </nav>
      </div>
    </footer>
  );
}
