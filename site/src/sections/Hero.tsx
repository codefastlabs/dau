import { DownloadButton } from "#components/DownloadButton";
import { countMarks, MarkedText } from "#components/MarkedText";
import { offeredBuild } from "#data/site-data";
import { TonePlacement } from "#models/TonePlacement";
import type { SectionProps } from "#sections/context";

const button =
  "box-border inline-flex h-14 w-full items-center justify-center gap-2.5 rounded-full border-0 no-underline min-[641px]:w-auto";
const note = "m-0 mt-3 hidden text-[15px] leading-normal text-pretty text-slate";

/**
 * Hero: the one idea of the page, one button and the typing animation, all within a MacBook's first
 * screen. What else a reader asks before downloading has its own section below.
 */
export function Hero(props: SectionProps) {
  const { messages } = props;
  const t = messages.hero;
  const beta = offeredBuild?.betaNumber !== undefined;
  return (
    <section id="top">
      <div className="mx-auto box-border flex max-w-[1168px] flex-col gap-9 px-6 pt-8 pb-20 min-[901px]:gap-12 min-[901px]:pt-14 min-[901px]:pb-[104px]">
        <div className="flex min-w-0 flex-col min-[901px]:items-center min-[901px]:text-center">
          <span className="text-[13px] font-bold tracking-[1px] text-ink-soft uppercase">
            {t.eyebrow}
          </span>
          <h1 className="marks-land m-0 mt-4 text-[clamp(36px,4.4vw,60px)] leading-[1.22] font-extrabold tracking-[-1.4px] text-balance text-charcoal min-[901px]:leading-[1.2] min-[901px]:tracking-[-1.8px]">
            <MarkedText text={t.title} /> <br className="max-[900px]:hidden" />
            <MarkedText text={t.titleSecond} from={countMarks(t.title)} />
          </h1>
          <p className="m-0 mt-5 text-[clamp(17px,1.6vw,21px)] leading-[1.6] text-pretty text-slate">
            {t.subtitle}
          </p>
          <div className="mt-8 flex flex-wrap gap-3 min-[901px]:justify-center">
            <DownloadButton
              {...props}
              className={`${button} bg-action px-8 text-lg font-bold text-on-action`}
            >
              {t.download}
            </DownloadButton>
          </div>
          <p className={`${note} phone:block`}>{messages.sendToMac.note}</p>
          <p className={`${note} other-computer:block`}>{messages.copyLink.macOnly}</p>
          <span className="mt-4 text-[15px] leading-normal text-muted phone:hidden">
            {beta ? t.betaRequirements : t.requirements}
          </span>
          <span className="mt-3 hidden text-[15px] leading-normal text-muted phone:block">
            {beta ? t.phoneBeta : t.phoneRequirements}
          </span>
        </div>
        <div className="flex min-w-0 justify-center [&>div]:max-w-[800px]">
          <TonePlacement messages={messages} />
        </div>
      </div>
    </section>
  );
}
