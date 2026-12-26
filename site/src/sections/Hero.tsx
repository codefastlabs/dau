import { DownloadButton } from "#components/DownloadButton";
import { countMarks, MarkedText } from "#components/MarkedText";
import { press } from "#components/press";
import { ResultMark } from "#components/ResultMark";
import { homebrewCask, measuredAppCount, offeredBuild } from "#data/site-data";
import { format } from "#i18n/locale";
import { repositoryUrl } from "#links";
import { TonePlacement } from "#models/TonePlacement";
import type { SectionProps } from "#sections/context";
import { formatMegabytes } from "#sections/formatting";

const button =
  "box-border inline-flex h-14 w-full items-center justify-center gap-2.5 rounded-full border-0 no-underline min-[641px]:h-[52px] min-[641px]:w-auto";
const note = "m-0 mt-3 hidden text-[15px] leading-normal text-pretty text-slate";
const metaLink = "font-semibold text-ink underline";

/**
 * Hero: the one idea of the page, the main button, what a reader asks before downloading and the
 * typing animation, all within a MacBook's first screen.
 */
export function Hero(props: SectionProps) {
  const { locale, messages } = props;
  const t = messages.hero;
  const d = messages.download;
  const beta = offeredBuild?.betaNumber;
  const release = offeredBuild
    ? beta === undefined
      ? format(t.stable, { version: offeredBuild.shortVersion })
      : format(t.beta, { beta })
    : d.versionPlaceholder;
  const size = offeredBuild?.lengthBytes
    ? format(d.sizeValue, { size: formatMegabytes(offeredBuild.lengthBytes, locale) })
    : d.sizePlaceholder;
  return (
    <section id="top">
      <div className="mx-auto box-border flex max-w-[1168px] flex-col gap-[26px] px-6 pt-[26px] pb-[88px] min-[901px]:gap-7 min-[901px]:pt-[34px] min-[901px]:pb-[104px]">
        <div className="flex min-w-0 flex-col min-[901px]:items-center min-[901px]:text-center">
          <span className="text-[13px] font-bold tracking-[1px] text-ink-soft uppercase">
            {t.eyebrow}
            <span className="max-[640px]:hidden">{t.eyebrowSuffix}</span>
          </span>
          <h1 className="marks-land m-0 mt-3 text-[clamp(36px,4.4vw,60px)] leading-[1.16] font-extrabold tracking-[-1.4px] text-balance text-charcoal min-[901px]:leading-[1.14] min-[901px]:tracking-[-1.8px]">
            <MarkedText text={t.title} /> <br className="max-[900px]:hidden" />
            <MarkedText text={t.titleSecond} from={countMarks(t.title)} />
          </h1>
          <p className="m-0 mt-3.5 text-[clamp(17px,1.5vw,19px)] leading-normal text-pretty text-slate">
            {t.subtitle}
          </p>
          <div className="mt-[22px] flex flex-wrap gap-3 min-[901px]:justify-center">
            <DownloadButton
              {...props}
              className={`${button} bg-action px-7 text-lg font-bold text-on-action min-[641px]:text-[17px]`}
            >
              {t.download}
            </DownloadButton>
            <a
              href="#measured"
              className={`${button} ${press} bg-ink/8 px-6 text-base font-semibold text-ink phone:hidden`}
            >
              {format(t.apps, { count: measuredAppCount })}
            </a>
          </div>
          <p className={`${note} phone:block`}>{messages.sendToMac.note}</p>
          <p className={`${note} other-computer:block`}>{messages.copyLink.macOnly}</p>
          <ul className="m-0 mt-[18px] flex list-none flex-wrap gap-x-[26px] gap-y-2 p-0 text-[15px] text-charcoal min-[901px]:justify-center phone:hidden">
            {t.facts.map((fact) => (
              <li key={fact} className="inline-flex items-center gap-2">
                <ResultMark result="right" className="size-[18px]" />
                {fact}
              </li>
            ))}
          </ul>
          <span className="mt-[9px] text-sm leading-normal text-muted phone:hidden">
            {release} · {size}
            {homebrewCask ? (
              <>
                {" · "}
                <a href="#homebrew" className={metaLink}>
                  {t.homebrew}
                </a>
              </>
            ) : null}
            {" · "}
            <a href={repositoryUrl} className={metaLink}>
              {t.source}
            </a>
          </span>
          <span className="mt-2.5 hidden text-sm leading-normal text-muted phone:block">
            {beta === undefined ? t.phoneRequirements : t.phoneBeta}
          </span>
        </div>
        <div className="flex min-w-0 justify-center [&>div]:max-w-[800px]">
          <TonePlacement messages={messages} />
        </div>
      </div>
    </section>
  );
}
