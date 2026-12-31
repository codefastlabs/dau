import { useEffect, useState } from "react";
import { AppIcon } from "#components/AppIcon";
import { LanguageLink } from "#components/LanguageLink";
import { press } from "#components/press";
import { localizedPath } from "#i18n/locale";
import type { SectionProps } from "#sections/context";

const link = "inline-flex min-h-11 items-center text-[15px] font-medium text-charcoal no-underline";

/** Distance scrolled before the bar gets its background. */
const scrolledAfterPx = 8;

function useScrolled(): boolean {
  const [scrolled, setScrolled] = useState(false);
  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > scrolledAfterPx);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);
  return scrolled;
}

/**
 * Navigation: logo, the three things readers look for, the language and, on a Mac, the main button.
 * On a page other than the home page, `path` says which, and the links lead back home.
 */
export function Nav({ locale, messages, path = "/" }: SectionProps & { path?: string }) {
  const t = messages.nav;
  const home = path === "/" ? "" : localizedPath("/", locale);
  const scrolled = useScrolled();
  return (
    <header
      id="nav"
      className={`sticky top-0 z-20 transition-[background-color,box-shadow] duration-200 motion-reduce:transition-none ${
        scrolled
          ? "bg-paper/88 shadow-[0_1px_0_color-mix(in_srgb,var(--color-ink)_10%,transparent)] backdrop-blur-[12px] supports-[not(backdrop-filter:blur(1px))]:bg-paper"
          : "bg-transparent"
      }`}
    >
      <nav
        aria-label={t.label}
        className="mx-auto box-border flex max-w-[1168px] items-center gap-3 px-4 py-3.5 whitespace-nowrap min-[400px]:gap-6 min-[400px]:px-6"
      >
        <a
          href={home || "#top"}
          className="inline-flex min-h-11 items-center gap-2.5 text-xl font-extrabold text-charcoal no-underline"
        >
          <AppIcon size={32} marksLand />
          Dấu
        </a>
        <div className="ml-5 hidden gap-7 min-[760px]:flex">
          <a href={`${home}#measured`} className={link}>
            {t.apps}
          </a>
          <a href={`${home}#privacy`} className={link}>
            {t.privacy}
          </a>
          <a href={`${home}#faq`} className={link}>
            {t.faq}
          </a>
        </div>
        <div className="ml-auto flex items-center gap-3 min-[400px]:gap-5">
          <LanguageLink path={path} from={locale} label={t.otherLanguage} className={link} />
          {/* Not on a Mac, the hero and the download section have a button of their own instead. */}
          <a
            href={`${home}#download`}
            className={`inline-flex min-h-11 items-center rounded-full bg-action px-4 text-[15px] font-bold text-on-action no-underline min-[400px]:px-5 non-mac:hidden ${press}`}
          >
            {t.download}
          </a>
        </div>
      </nav>
    </header>
  );
}
