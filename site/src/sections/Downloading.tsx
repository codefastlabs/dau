import { useEffect, type ReactNode } from "react";
import { countMarks, MarkedText } from "#components/MarkedText";
import { PermissionDialog } from "#components/PermissionDialog";
import { appImageSources, imageAt, startSteps } from "#data/app-images";
import { downloadUrl, startMark } from "#data/site-data";
import { localizedPath, type Locale } from "#i18n/locale";
import type { SectionProps } from "#sections/context";

const link = "font-bold text-ink underline";

/**
 * Starts the download when a button of the site opened the page. The mark leaves the address
 * first, so a reload shows the steps without downloading again. A reader who follows a shared
 * link has nothing downloading, so they go to the download section instead.
 */
function useDownloadOnArrival(locale: Locale) {
  useEffect(() => {
    if (window.location.hash === startMark) {
      window.history.replaceState(window.history.state, "", window.location.pathname);
      window.location.assign(downloadUrl);
      return;
    }
    const [visit] = performance.getEntriesByType("navigation") as PerformanceNavigationTiming[];
    const fromSite = document.referrer.startsWith(window.location.origin);
    if (visit?.type === "navigate" && !fromSite) {
      window.location.replace(`${localizedPath("/", locale)}#download`);
    }
  }, [locale]);
}

/** A part of an app window: the picture at `scale`, moved so its point `corner` is in the corner. */
function Crop({
  step,
  scale,
  corner,
  size,
  locale,
}: {
  step: number;
  scale: number;
  corner: [number, number];
  size: [number, number];
  locale: Locale;
}) {
  const image = imageAt(startSteps, step);
  return (
    <div
      className="relative flex-none overflow-hidden rounded-[14px] shadow-[0_12px_30px_color-mix(in_srgb,var(--color-shade)_14%,transparent),0_0_0_0.5px_color-mix(in_srgb,var(--color-shade)_16%,transparent)]"
      style={{ width: size[0], height: size[1] }}
    >
      <img
        {...appImageSources(image, locale)}
        alt=""
        width={Math.round(image.width * scale)}
        height={Math.round(image.height * scale)}
        className="absolute max-w-none"
        style={{ left: -corner[0] * scale, top: -corner[1] * scale }}
      />
    </div>
  );
}

/** What a reader sees once the download has started: the three things left to do, one card each. */
export function Downloading({ locale, messages }: SectionProps) {
  const t = messages.downloading;
  useDownloadOnArrival(locale);
  const pictures: ReactNode[] = [
    <Crop key="drag" step={0} scale={0.5} corner={[130, 96]} size={[320, 214]} locale={locale} />,
    <div key="allow" className="[--u:1px]">
      <PermissionDialog messages={messages} />
    </div>,
    <Crop
      key="method"
      step={5}
      scale={0.72}
      corner={[296, 70]}
      size={[330, 214]}
      locale={locale}
    />,
  ];
  return (
    <div className="mx-auto box-content flex max-w-[1120px] flex-col gap-[26px] px-6 pt-[26px] pb-16">
      <div className="flex flex-col gap-2.5">
        <h1 className="marks-land m-0 text-[clamp(32px,3.6vw,46px)] leading-[1.16] font-extrabold tracking-[-1px] text-balance text-charcoal">
          <MarkedText text={t.title} />
          <span className="text-title-tail">
            <MarkedText text={t.titleTail} from={countMarks(t.title)} />
          </span>
        </h1>
        <p className="m-0 text-[17px] leading-normal text-slate">
          {t.again}{" "}
          <a href={downloadUrl} className={link}>
            {t.againLink}
          </a>
        </p>
      </div>
      <ol className="m-0 grid list-none grid-cols-1 gap-[18px] p-0 min-[960px]:grid-cols-3">
        {t.steps.map((step, position) => (
          <li
            key={step.title}
            className="flex min-w-0 flex-col overflow-hidden rounded-3xl border border-ink/8 bg-card"
          >
            <div
              aria-hidden="true"
              className="flex h-[262px] items-center justify-center overflow-hidden bg-ink-haze"
            >
              {pictures[position]}
            </div>
            <div className="grid grid-cols-[auto_minmax(0,1fr)] gap-x-3.5 gap-y-1 px-6 pt-[22px] pb-[26px]">
              <span
                aria-hidden="true"
                className="row-span-2 flex size-[34px] items-center justify-center rounded-full bg-action text-[17px] font-extrabold text-on-action"
              >
                {position + 1}
              </span>
              <h2 className="m-0 pt-1 text-xl leading-[1.3] font-extrabold text-balance text-charcoal">
                {step.title}
              </h2>
              <p className="m-0 mt-1 text-base leading-normal text-pretty text-slate">
                {step.text}
              </p>
            </div>
          </li>
        ))}
      </ol>
      <p className="m-0 text-[17px] leading-normal text-slate">
        {t.help}{" "}
        <a href={`${localizedPath("/", locale)}#faq`} className={link}>
          {t.helpLink}
        </a>
        .
      </p>
    </div>
  );
}
