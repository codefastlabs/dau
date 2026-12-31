import type { ReactNode } from "react";
import { AppIcon } from "#components/AppIcon";
import { privacyPath } from "#data/site-data";
import { localizedPath } from "#i18n/locale";
import type { SectionProps } from "#sections/context";

function LineIcon({ children }: { children: ReactNode }) {
  return (
    <svg
      width="44"
      height="44"
      viewBox="0 0 24 24"
      fill="none"
      strokeWidth="1.7"
      strokeLinecap="round"
      strokeLinejoin="round"
      className="stroke-cream"
    >
      {children}
    </svg>
  );
}

function Place({ label, box, children }: { label: string; box: string; children: ReactNode }) {
  return (
    <span className="flex flex-col items-center gap-3 text-[17px] font-bold">
      <span
        className={`box-border flex size-[92px] items-center justify-center rounded-[26px] ${box}`}
      >
        {children}
      </span>
      {label}
    </span>
  );
}

/** The privacy promise, on Ink: typing goes to the app and nowhere else (N2); the detail has its page. */
export function PrivacyPromise({ locale, messages }: SectionProps) {
  const t = messages.privacyPromise;
  return (
    <section id="privacy" className="bg-navy text-cream">
      <div className="mx-auto box-border flex max-w-[1168px] flex-col items-center gap-[clamp(40px,5vw,64px)] px-6 py-[clamp(88px,11.25vw,144px)] text-center">
        <h2
          data-reveal
          className="m-0 text-[clamp(42px,7.4vw,94px)] leading-[1.18] font-extrabold tracking-[-2px] text-balance"
        >
          {t.title}
        </h2>
        <div
          // The figure is markup, not a picture file, so it takes the image role with a label.
          // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
          role="img"
          aria-label={t.figure}
          className="flex flex-col items-center gap-[18px] min-[868px]:flex-row min-[868px]:items-start min-[868px]:gap-7"
        >
          <Place label={t.app} box="bg-cream/10">
            <LineIcon>
              <path d="M5 6h14v9H5zM3 19h18" />
            </LineIcon>
          </Place>
          <span className="h-10 w-[3px] rounded-sm bg-ink-pale min-[868px]:mt-[45px] min-[868px]:h-[3px] min-[868px]:w-[88px]" />
          <Place label={t.inputMethod} box="[&_rect]:fill-ink-deep">
            <AppIcon size={92} />
          </Place>
          <span className="privacy-cut">
            <span className="absolute top-1/2 left-1/2 flex size-[34px] -translate-1/2 items-center justify-center rounded-full bg-vermilion">
              <svg
                width="16"
                height="16"
                viewBox="0 0 16 16"
                strokeWidth="2.6"
                strokeLinecap="round"
                className="stroke-snow"
              >
                <path d="M3.5 3.5l9 9M12.5 3.5l-9 9" />
              </svg>
            </span>
          </span>
          <span className="text-ink-pale">
            <Place label={t.internet} box="border-2 border-dashed border-ink-pale/60">
              <LineIcon>
                <path d="M7 18h10a4 4 0 0 0 .6-8A6 6 0 0 0 6 9.5 4.3 4.3 0 0 0 7 18z" />
              </LineIcon>
            </Place>
          </span>
        </div>
        <p className="on-ink m-0 max-w-[640px] text-[clamp(17px,1.6vw,20px)] leading-relaxed text-pretty text-cream/85">
          {t.text}{" "}
          <a href={localizedPath(privacyPath, locale)} className="font-bold text-cream underline">
            {t.link}
          </a>
        </p>
      </div>
    </section>
  );
}
