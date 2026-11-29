import { useEffect, useRef, useState } from "react";
import { AppIcon } from "#components/AppIcon";
import { DownloadButton } from "#components/DownloadButton";
import { LanguageLink } from "#components/LanguageLink";
import { repositoryUrl } from "#links";
import type { SectionProps } from "#sections/context";

const link = "text-slate no-underline";

/** The sections the bar links to, in page order; the one on screen is highlighted. */
const sectionIds = ["features", "typing-table", "privacy", "faq"] as const;
type SectionId = (typeof sectionIds)[number];

/** Distance scrolled before the bar gets its background. */
const scrolledAfterPx = 8;

/** Reports the section crossing a band just under the sticky bar, and whether the page has scrolled. */
function useCurrentSection(): { current: SectionId | undefined; scrolled: boolean } {
  const [current, setCurrent] = useState<SectionId | undefined>();
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > scrolledAfterPx);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    const crossing = new Set<SectionId>();
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          const id = entry.target.id as SectionId;
          if (entry.isIntersecting) crossing.add(id);
          else crossing.delete(id);
        }
        setCurrent(sectionIds.find((id) => crossing.has(id)));
      },
      { rootMargin: "-80px 0px -55% 0px" },
    );
    for (const id of sectionIds) {
      const element = document.getElementById(id);
      if (element) observer.observe(element);
    }
    return () => observer.disconnect();
  }, []);

  return { current, scrolled };
}

/** 1. Navigation: logo, section links with the current one marked, and the main button. */
export function Nav({ locale, messages, pageUrl }: SectionProps) {
  const t = messages.nav;
  const { current, scrolled } = useCurrentSection();
  const [menuOpen, setMenuOpen] = useState(false);
  const menuButton = useRef<HTMLButtonElement>(null);
  const header = useRef<HTMLElement>(null);

  useEffect(() => {
    if (!menuOpen) return;
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key !== "Escape") return;
      setMenuOpen(false);
      menuButton.current?.focus();
    };
    const closeOnOutsidePress = (event: PointerEvent) => {
      if (!header.current?.contains(event.target as Node)) setMenuOpen(false);
    };
    document.addEventListener("keydown", closeOnEscape);
    document.addEventListener("pointerdown", closeOnOutsidePress);
    return () => {
      document.removeEventListener("keydown", closeOnEscape);
      document.removeEventListener("pointerdown", closeOnOutsidePress);
    };
  }, [menuOpen]);

  const sections: { id: SectionId; label: string }[] = [
    { id: "features", label: t.features },
    { id: "typing-table", label: t.typingTable },
    { id: "privacy", label: t.privacy },
    { id: "faq", label: t.faq },
  ];
  const ariaCurrent = (id: SectionId) => (current === id ? "location" : undefined);

  return (
    <header
      ref={header}
      className={`sticky top-0 z-20 transition-[background-color,box-shadow] duration-200 motion-reduce:transition-none ${
        scrolled
          ? "bg-paper/88 shadow-[0_1px_0_color-mix(in_srgb,var(--color-ink)_10%,transparent)] backdrop-blur-[12px] supports-[not(backdrop-filter:blur(1px))]:bg-paper"
          : "bg-transparent"
      }`}
    >
      <nav
        aria-label={t.label}
        className="mx-auto box-content flex max-w-[1120px] flex-wrap items-center gap-x-1 gap-y-3 px-3 py-3 text-[15px] whitespace-nowrap min-[641px]:gap-x-3 min-[641px]:px-6 min-[641px]:py-[18px] nav:gap-x-7"
      >
        <a
          href="#top"
          className="flex items-center gap-2.5 text-xl font-extrabold text-charcoal no-underline"
        >
          <AppIcon size={32} />
          Dấu
        </a>
        <span className="flex-1" />
        <span className="hidden gap-7 nav:flex">
          {sections.map(({ id, label }) => (
            <a
              key={id}
              href={`#${id}`}
              aria-current={ariaCurrent(id)}
              data-label={label}
              className={`${link} flex flex-col items-center pb-[3px] transition-colors duration-200 after:invisible after:h-0 after:overflow-hidden after:font-bold after:content-[attr(data-label)] aria-[current=location]:font-bold aria-[current=location]:text-ink aria-[current=location]:shadow-[0_2px_0_var(--color-ink)] motion-reduce:transition-none`}
            >
              {label}
            </a>
          ))}
          <a href={repositoryUrl} className={`${link} pb-[3px]`}>
            {t.github}
          </a>
        </span>
        <button
          ref={menuButton}
          type="button"
          aria-expanded={menuOpen}
          aria-controls="menu"
          onClick={() => setMenuOpen((open) => !open)}
          className="inline-flex min-h-11 cursor-pointer items-center gap-1.5 border-0 bg-transparent px-1.5 font-sans text-[15px] font-semibold text-ink nav:hidden"
        >
          <svg aria-hidden="true" width="16" height="16" viewBox="0 0 16 16">
            <path
              d="M2 4h12M2 8h12M2 12h12"
              strokeWidth="1.8"
              strokeLinecap="round"
              fill="none"
              className="stroke-ink"
            />
          </svg>
          {t.sections}
        </button>
        <LanguageLink path="/" from={locale} label={t.otherLanguage} className={link} />
        <DownloadButton
          href="#download"
          className="box-border rounded-full border-0 bg-action px-3.5 py-[9px] text-[15px] font-bold text-on-action no-underline min-[641px]:px-[18px]"
          copyLabel={messages.copyLink.label}
          copiedMessage={messages.copyLink.copied}
          pageUrl={pageUrl}
        >
          {t.download}
        </DownloadButton>
      </nav>
      <div
        id="menu"
        hidden={!menuOpen}
        className="absolute top-[68px] right-3 left-3 flex flex-col rounded-2xl bg-card p-1.5 shadow-[0_0_0_1px_color-mix(in_srgb,var(--color-ink)_10%,transparent),0_14px_34px_color-mix(in_srgb,var(--color-shade)_20%,transparent)] nav:hidden!"
      >
        {sections.map(({ id, label }) => (
          <a
            key={id}
            href={`#${id}`}
            aria-current={ariaCurrent(id)}
            onClick={() => setMenuOpen(false)}
            className="flex min-h-12 items-center rounded-[10px] px-3.5 text-base text-slate no-underline aria-[current=location]:bg-ink/8 aria-[current=location]:font-bold aria-[current=location]:text-ink"
          >
            {label}
          </a>
        ))}
        <a
          href={repositoryUrl}
          className="flex min-h-12 items-center rounded-[10px] px-3.5 text-base text-slate no-underline"
        >
          {t.github}
        </a>
      </div>
    </header>
  );
}
