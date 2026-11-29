import type { ReactNode } from "react";
import { AppIcon } from "#components/AppIcon";
import { MacAlert, MacBar, MacButton, MacStage, MacWindow } from "#components/MacMock";
import type { Messages } from "#i18n/vi";
import { emphasize } from "#sections/emphasize";

type Illustrations = Messages["download"]["firstOpenArt"];

/** The disk image window: the Dấu icon, an arrow and the Applications folder. */
function PrepareArt({ art }: { art: Illustrations }) {
  return (
    <MacStage
      label={art.prepare.label}
      className="h-[220px] w-[216px] min-[1100px]:h-[244px] sm:w-full"
    >
      <MacWindow title="Dấu" width={196} wideWidth={300}>
        <div className="flex h-28 items-center justify-center gap-1 bg-window text-[10.5px] min-[1100px]:h-[150px] min-[1100px]:gap-2.5">
          <div className="flex w-[68px] flex-col items-center gap-1 min-[1100px]:w-24 min-[1100px]:[&>svg]:size-16">
            <AppIcon size={46} />
            <span>Dấu</span>
          </div>
          <svg width="26" height="20" viewBox="0 0 26 20" aria-hidden="true" className="flex-none">
            <path
              d="M2 10 H22 M15 4 L22 10 L15 16"
              fill="none"
              strokeWidth="2.5"
              strokeLinecap="round"
              strokeLinejoin="round"
              className="stroke-ink/50"
            />
          </svg>
          <div className="flex w-[68px] flex-col items-center gap-1 min-[1100px]:w-24 min-[1100px]:[&>svg]:size-16">
            <svg width="46" height="46" viewBox="0 0 128 128" aria-hidden="true">
              <path
                d="M10 30 Q10 22 18 22 H50 Q55 22 58 27 L62 33 H110 Q118 33 118 41 V100 Q118 108 110 108 H18 Q10 108 10 100 Z"
                className="fill-folder-back"
              />
              <path
                d="M10 44 Q10 38 16 38 H112 Q118 38 118 44 V100 Q118 108 110 108 H18 Q10 108 10 100 Z"
                className="fill-folder-front"
              />
              <g fill="none" strokeWidth="5" strokeLinecap="round" className="stroke-folder-mark">
                <path d="M54 92 L64 56 L74 92" />
                <path d="M50 80 H78" />
              </g>
            </svg>
            <span>{art.prepare.folder}</span>
          </div>
        </div>
      </MacWindow>
    </MacStage>
  );
}

/** The "Not Opened" alert, with Done highlighted. */
function NotOpenedArt({ art }: { art: Illustrations }) {
  return (
    <MacStage
      label={art.notOpened.label}
      className="h-[220px] w-[216px] min-[1100px]:h-[244px] sm:w-full"
    >
      <MacAlert
        icon={<AppIcon size={32} />}
        title={art.notOpened.title}
        width={188}
        wideWidth={244}
      >
        <MacBar width={142} wideWidth={190} />
        <span className="mb-[5px] block">
          <MacBar width={104} wideWidth={140} />
        </span>
        <MacButton>{art.trash}</MacButton>
        <MacButton primary highlighted className="mt-[3px]">
          {art.done}
        </MacButton>
      </MacAlert>
    </MacStage>
  );
}

/** The Privacy & Security pane, with Open Anyway highlighted on the blocked line. */
function SettingsArt({ art }: { art: Illustrations }) {
  const t = art.settings;
  return (
    <MacStage label={t.label} className="h-[220px] w-[216px] min-[1100px]:h-[244px] sm:w-full">
      <MacWindow title={t.windowTitle} width={198} wideWidth={316} className="bg-settings">
        <div className="flex flex-col gap-[7px] px-[9px] pt-[9px] pb-2.5 text-[10.5px]">
          <MacBar width={70} />
          <span className="px-0.5 font-semibold">{t.security}</span>
          <div className="rounded-lg border border-hairline/6 bg-dialog">
            <div className="flex items-center gap-1.5 p-2">
              <span className="flex-1 leading-[13px]">{t.blocked}</span>
              <MacButton primary highlighted height={20} className="w-auto! flex-none px-2.5">
                {art.openAnyway}
              </MacButton>
            </div>
            <div className="ml-2 h-px bg-hairline/7" />
            <div className="flex items-center justify-between gap-1.5 p-2">
              <span className="leading-[13px]">{t.allowFrom}</span>
              <span className="h-3 w-[34px] flex-none rounded-md bg-placeholder" />
            </div>
          </div>
          <MacBar width={140} />
        </div>
      </MacWindow>
    </MacStage>
  );
}

/** The "Open Anyway" confirmation, with Open Anyway highlighted and the Touch ID prompt below. */
function ConfirmArt({ art }: { art: Illustrations }) {
  const t = art.confirm;
  return (
    <MacStage
      label={t.label}
      className="h-[220px] w-[216px] gap-[7px] min-[1100px]:h-[244px] sm:w-full"
    >
      <MacAlert
        icon={<AppIcon size={28} />}
        title={t.title}
        width={188}
        wideWidth={244}
        className="gap-1 px-3 py-2.5"
      >
        <MacBar width={142} wideWidth={190} />
        <span className="mb-1 block">
          <MacBar width={104} wideWidth={140} />
        </span>
        <MacButton>{art.trash}</MacButton>
        <MacButton primary highlighted className="my-[3px]">
          {art.openAnyway}
        </MacButton>
        <MacButton>{art.done}</MacButton>
      </MacAlert>
      <div className="mac-pill box-border flex h-7 w-[188px] max-w-full flex-none items-center justify-center gap-1.5 rounded-full bg-dialog/97 text-[10.5px] min-[1100px]:w-[244px]">
        <svg
          width="16"
          height="16"
          viewBox="0 0 24 24"
          aria-hidden="true"
          fill="none"
          strokeWidth="1.8"
          strokeLinecap="round"
          className="stroke-charcoal"
        >
          <path d="M5 10a7 7 0 0 1 14 0" />
          <path d="M8 20c-1-2-1.5-4-1.5-6.5a5.5 5.5 0 0 1 11 0c0 2 .3 3.8 1 5.5" />
          <path d="M12 20c-.8-1.8-1-3.5-1-6a1 1 0 0 1 2 0c0 2 .4 3.6 1.4 5" />
        </svg>
        <span className="font-semibold">{t.touchId}</span>
        <span className="text-graphite">{t.or}</span>
        <span className="inline-flex h-4 items-center gap-[3px] rounded-lg bg-hairline/7 px-2">
          {[0, 1, 2, 3, 4, 5].map((dot) => (
            <span key={dot} className="size-1 rounded-full bg-graphite" />
          ))}
        </span>
      </div>
    </MacStage>
  );
}

function Step({
  badge,
  art,
  text,
  last = false,
  endOfRow = false,
}: {
  badge: ReactNode;
  art: ReactNode;
  text: ReactNode;
  last?: boolean;
  /** The last card of a row in the 2 × 2 grid from 1100 px has no chevron after it. */
  endOfRow?: boolean;
}) {
  return (
    <li className="relative flex min-w-0 list-none flex-col gap-2.5 rounded-2xl border border-ink/8 bg-card p-3.5 min-[1100px]:gap-4 min-[1100px]:p-5">
      {badge}
      <div className="flex justify-center min-[390px]:max-sm:[zoom:1.28] min-[1100px]:[zoom:1.2]">
        {art}
      </div>
      <span className="text-[15px] leading-relaxed text-slate">{text}</span>
      {last ? null : (
        <svg
          aria-hidden="true"
          width="28"
          height="28"
          viewBox="0 0 28 28"
          className={`absolute -bottom-[34px] left-1/2 -translate-x-1/2 rotate-90 ${endOfRow ? "min-[1100px]:hidden" : ""} min-[1100px]:top-[206px] min-[1100px]:-right-[30px] min-[1100px]:bottom-auto min-[1100px]:left-auto min-[1100px]:translate-x-0 min-[1100px]:rotate-0`}
        >
          <circle cx="14" cy="14" r="13" className="fill-card stroke-ink/18" />
          <path
            d="M11.5 8.5 L17 14 L11.5 19.5"
            fill="none"
            strokeWidth="2.2"
            strokeLinecap="round"
            strokeLinejoin="round"
            className="stroke-ink"
          />
        </svg>
      )}
    </li>
  );
}

function NumberBadge({ n }: { n: number }) {
  return (
    <span
      aria-hidden="true"
      className="inline-flex size-[26px] items-center justify-center rounded-full bg-action text-sm font-bold text-on-action"
    >
      {n}
    </span>
  );
}

/**
 * The first-open walk-through: a preparation card and the three Gatekeeper steps, each with a
 * drawn illustration. The step sentences are real text; the drawings carry only a short label.
 */
export function FirstOpenSteps({ messages }: { messages: Messages["download"] }) {
  const art = messages.firstOpenArt;
  const [notOpened = "", settings = "", confirm = ""] = messages.firstOpenSteps;
  return (
    <ol
      // Safari drops the list semantics of a list with list-style: none.
      // oxlint-disable-next-line jsx-a11y/no-redundant-roles
      role="list"
      className="m-0 mt-2.5 mb-1.5 flex list-none flex-col gap-10 p-0 min-[1100px]:grid min-[1100px]:grid-cols-2 min-[1100px]:gap-8"
    >
      <Step
        badge={
          <span
            aria-hidden="true"
            className="inline-flex h-[26px] items-center self-start rounded-full bg-ink/8 px-3 text-[13px] font-bold text-ink"
          >
            {messages.firstOpenPrepareLabel}
          </span>
        }
        art={<PrepareArt art={art} />}
        text={emphasize(messages.firstOpenPrepare)}
      />
      <Step
        badge={<NumberBadge n={1} />}
        art={<NotOpenedArt art={art} />}
        text={emphasize(notOpened)}
        endOfRow
      />
      <Step
        badge={<NumberBadge n={2} />}
        art={<SettingsArt art={art} />}
        text={emphasize(settings)}
      />
      <Step
        badge={<NumberBadge n={3} />}
        art={<ConfirmArt art={art} />}
        text={emphasize(confirm)}
        last
      />
    </ol>
  );
}
