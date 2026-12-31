import { homeLead, homePadding } from "#components/HomeHeading";
import { press } from "#components/press";
import { supportPath } from "#data/site-data";
import { localizedPath } from "#i18n/locale";
import { issuesUrl, repositoryUrl } from "#links";
import type { SectionProps } from "#sections/context";

/** Who makes Dấu and three ways to help (D39); the support page holds the rest. */
export function GetInvolved({ locale, messages }: SectionProps) {
  const t = messages.getInvolved;
  const ways = [
    { label: t.report, href: issuesUrl },
    { label: t.code, href: repositoryUrl },
    { label: t.donate, href: localizedPath(supportPath, locale) },
  ];
  return (
    <section id="contribute">
      <div
        className={`mx-auto box-border flex max-w-[768px] flex-col items-center gap-[22px] text-center ${homePadding}`}
      >
        <h2 className="m-0 text-[clamp(30px,3.6vw,44px)] leading-[1.16] font-extrabold tracking-[-1px] text-balance text-charcoal">
          {t.title}
        </h2>
        <p className={homeLead}>{t.text}</p>
        <div className="flex flex-wrap justify-center gap-3">
          {ways.map(({ label, href }) => (
            <a
              key={label}
              href={href}
              className={`inline-flex min-h-12 items-center rounded-full bg-ink/8 px-6 text-base font-bold text-ink no-underline ${press}`}
            >
              {label}
            </a>
          ))}
        </div>
      </div>
    </section>
  );
}
