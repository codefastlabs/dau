import { useEffect, useRef, useState, type RefObject } from "react";
import { AppIcon } from "#components/AppIcon";
import { LanguageLink } from "#components/LanguageLink";
import { press } from "#components/press";
import { releaseRuns } from "#data/site-data";
import { localizedPath } from "#i18n/locale";
import { repositoryUrl } from "#links";
import type { SectionProps } from "#sections/context";

const link = "text-slate no-underline";

/** The sections the bar links to, in page order; the one on screen is highlighted. */
const sectionIds = [
  "day",
  "why",
  "measured",
  "tests",
  "privacy",
  "start",
  "typing-table",
  "app",
  "faq",
  "contribute",
] as const;
type SectionId = (typeof sectionIds)[number];

/** Distance scrolled before the bar gets its background. */
const scrolledAfterPx = 8;

/** Width of the fade at an edge of the link strip that hides more links. */
const fadePx = 56;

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

const scrollBehavior = (): ScrollBehavior =>
  window.matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth";

/** Which edges of the strip hide links; keeps the current link in view as the page scrolls. */
function useStrip(strip: RefObject<HTMLDivElement | null>, current: SectionId | undefined) {
  const [hidden, setHidden] = useState({ left: false, right: false });

  useEffect(() => {
    const element = strip.current;
    if (!element) return;
    const measure = () => {
      const end = element.scrollWidth - element.clientWidth;
      setHidden({ left: element.scrollLeft > 1, right: element.scrollLeft < end - 1 });
    };
    measure();
    element.addEventListener("scroll", measure, { passive: true });
    const resize = new ResizeObserver(measure);
    resize.observe(element);
    return () => {
      element.removeEventListener("scroll", measure);
      resize.disconnect();
    };
  }, [strip]);

  useEffect(() => {
    const element = strip.current;
    const target = current && element?.querySelector<HTMLElement>(`a[href="#${current}"]`);
    if (!element || !target || element.scrollWidth <= element.clientWidth) return;
    const start = target.offsetLeft;
    const end = start + target.offsetWidth;
    const visibleStart = element.scrollLeft + fadePx;
    const visibleEnd = element.scrollLeft + element.clientWidth - fadePx;
    if (start >= visibleStart && end <= visibleEnd) return;
    const left = start - (element.clientWidth - target.offsetWidth) / 2;
    element.scrollTo({ left, behavior: scrollBehavior() });
  }, [strip, current]);

  const page = (direction: -1 | 1) => {
    const element = strip.current;
    if (!element) return;
    element.scrollBy({ left: direction * element.clientWidth * 0.8, behavior: scrollBehavior() });
  };

  return { hidden, page };
}

function Chevron({ direction }: { direction: "left" | "right" }) {
  return (
    <svg
      width="14"
      height="14"
      viewBox="0 0 18 18"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.4"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d={direction === "left" ? "M11 3.5 5.5 9l5.5 5.5" : "M7 3.5 12.5 9 7 14.5"} />
    </svg>
  );
}

function GitHubIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 16 16" fill="currentColor" aria-hidden="true">
      <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.013 8.013 0 0016 8c0-4.42-3.58-8-8-8z" />
    </svg>
  );
}

const fadeLeft = `linear-gradient(to right, transparent 0, #000 ${fadePx}px)`;
const fadeRight = `linear-gradient(to left, transparent 0, #000 ${fadePx}px)`;

/**
 * Navigation: logo, a strip of section links with the current one marked, GitHub, and on a Mac the
 * main button. On a page other than the home page, `path` says which, and the links lead back home.
 */
export function Nav({ locale, messages, path = "/" }: SectionProps & { path?: string }) {
  const t = messages.nav;
  const home = path === "/" ? "" : localizedPath("/", locale);
  const { current, scrolled } = useCurrentSection();
  const strip = useRef<HTMLDivElement>(null);
  const { hidden, page } = useStrip(strip, current);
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

  // Tests is absent from the page until the offered build has its runs.
  const allSections: { id: SectionId; label: string }[] = [
    { id: "day", label: t.features },
    { id: "why", label: t.why },
    { id: "measured", label: t.measured },
    { id: "tests", label: t.tests },
    { id: "privacy", label: t.privacy },
    { id: "start", label: t.start },
    { id: "typing-table", label: t.typingTable },
    { id: "app", label: t.app },
    { id: "faq", label: t.faq },
    { id: "contribute", label: t.contribute },
  ];
  const sections = allSections.filter(({ id }) => id !== "tests" || releaseRuns);
  const ariaCurrent = (id: SectionId) => (current === id ? "location" : undefined);
  const mask = [hidden.left && fadeLeft, hidden.right && fadeRight].filter(Boolean).join(", ");

  return (
    <header
      id="nav"
      ref={header}
      className={`group sticky top-0 z-20 transition-[background-color,box-shadow] duration-200 motion-reduce:transition-none ${
        scrolled
          ? "bg-paper/88 shadow-[0_1px_0_color-mix(in_srgb,var(--color-ink)_10%,transparent)] backdrop-blur-[12px] supports-[not(backdrop-filter:blur(1px))]:bg-paper"
          : "bg-transparent"
      }`}
    >
      <nav
        aria-label={t.label}
        className="mx-auto box-content flex max-w-[1120px] flex-wrap items-center gap-x-2 gap-y-3 px-3 py-3 text-[15px] whitespace-nowrap min-[641px]:gap-x-3 min-[641px]:px-6 min-[641px]:py-[18px] min-[860px]:gap-x-7"
      >
        <a
          href={home || "#top"}
          className="flex items-center gap-2.5 text-xl font-extrabold text-charcoal no-underline"
        >
          <AppIcon size={32} marksLand />
          Dấu
        </a>
        <span className="flex-1 min-[641px]:hidden" />
        <div className="relative hidden min-w-0 flex-1 min-[641px]:block">
          <div
            ref={strip}
            style={mask ? { maskImage: mask, maskComposite: "intersect" } : undefined}
            className="-m-1.5 flex [scrollbar-width:none] gap-5 overflow-x-auto p-1.5 min-[860px]:gap-7 [&::-webkit-scrollbar]:hidden"
          >
            {sections.map(({ id, label }) => (
              <a
                key={id}
                href={`${home}#${id}`}
                aria-current={ariaCurrent(id)}
                data-label={label}
                className={`${link} flex flex-none flex-col items-center pb-[3px] transition-colors duration-200 after:invisible after:h-0 after:overflow-hidden after:font-bold after:content-[attr(data-label)] first:ml-auto aria-[current=location]:font-bold aria-[current=location]:text-ink aria-[current=location]:shadow-[0_2px_0_var(--color-ink)] motion-reduce:transition-none`}
              >
                {label}
              </a>
            ))}
          </div>
          {/* Mouse only: a keyboard reaches every link with Tab, and the strip scrolls to it. */}
          {(["left", "right"] as const).map((side) =>
            hidden[side] ? (
              <button
                key={side}
                type="button"
                tabIndex={-1}
                aria-hidden="true"
                onClick={() => page(side === "left" ? -1 : 1)}
                className={`absolute top-1/2 -mt-4 inline-flex size-8 cursor-pointer items-center justify-center rounded-full border-0 bg-paper p-0 text-ink opacity-0 shadow-[0_0_0_1px_color-mix(in_srgb,var(--color-shade)_12%,transparent),0_4px_12px_color-mix(in_srgb,var(--color-shade)_14%,transparent)] transition-opacity duration-200 group-hover:opacity-100 motion-reduce:transition-none ${
                  side === "left" ? "left-0" : "right-0"
                }`}
              >
                <Chevron direction={side} />
              </button>
            ) : null,
          )}
        </div>
        <a
          href={repositoryUrl}
          aria-label={t.github}
          className={`${link} order-1 inline-flex size-8 items-center justify-center min-[641px]:order-none`}
        >
          <GitHubIcon />
        </a>
        <LanguageLink path={path} from={locale} label={t.otherLanguage} className={link} />
        {/* Not on a Mac, the hero and the download section have a button of their own instead (Website.md, "Thanh điều hướng"). */}
        <a
          href={`${home}#download`}
          className={`box-border rounded-full border-0 bg-action px-3.5 py-[9px] text-[15px] font-bold text-on-action no-underline min-[641px]:px-[18px] non-mac:hidden ${press}`}
        >
          {t.download}
        </a>
        <button
          ref={menuButton}
          type="button"
          aria-expanded={menuOpen}
          aria-controls="menu"
          aria-label={t.sections}
          onClick={() => setMenuOpen((open) => !open)}
          className="order-2 -mr-3 -ml-[5px] inline-flex size-11 cursor-pointer items-center justify-center border-0 bg-transparent p-0 min-[641px]:hidden"
        >
          <svg aria-hidden="true" width="18" height="18" viewBox="0 0 16 16">
            <path
              d="M2 4h12M2 8h12M2 12h12"
              strokeWidth="1.8"
              strokeLinecap="round"
              fill="none"
              className="stroke-ink"
            />
          </svg>
        </button>
      </nav>
      <div
        id="menu"
        hidden={!menuOpen}
        className="absolute top-[calc(100%-4px)] right-3 left-3 flex max-h-[calc(100dvh-80px)] flex-col overflow-y-auto rounded-2xl bg-card p-1.5 shadow-[0_0_0_1px_color-mix(in_srgb,var(--color-ink)_10%,transparent),0_14px_34px_color-mix(in_srgb,var(--color-shade)_20%,transparent)] min-[641px]:hidden!"
      >
        {sections.map(({ id, label }) => (
          <a
            key={id}
            href={`${home}#${id}`}
            aria-current={ariaCurrent(id)}
            onClick={() => setMenuOpen(false)}
            className="flex min-h-12 flex-none items-center rounded-[10px] px-3.5 text-base text-slate no-underline aria-[current=location]:bg-ink/8 aria-[current=location]:font-bold aria-[current=location]:text-ink"
          >
            {label}
          </a>
        ))}
      </div>
    </header>
  );
}
