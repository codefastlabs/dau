import type { ReactNode } from "react";
import { MacAlert, MacBar, MacButton, MacIcon, MacStage, MacWindow, u } from "#components/MacMock";
import type { Messages } from "#i18n/vi";
import { emphasize } from "#sections/emphasize";

type Illustrations = Messages["download"]["firstOpenArt"];

/** Height of every step's backdrop, in design units. */
const STAGE_HEIGHT = 240;

/** The disk image window: the Dấu icon, an arrow and the Applications folder. */
function PrepareArt({ art }: { art: Illustrations }) {
  return (
    <MacStage label={art.prepare.label} height={STAGE_HEIGHT}>
      <MacWindow title="Dấu" width={196}>
        <div
          className="flex items-center justify-center bg-cream text-than"
          style={{ height: u(150), gap: u(6), fontSize: u(10.5) }}
        >
          <div className="flex flex-col items-center" style={{ width: u(68), gap: u(5) }}>
            <MacIcon size={52} />
            <span>Dấu</span>
          </div>
          <svg
            viewBox="0 0 26 20"
            aria-hidden="true"
            className="flex-none"
            style={{ width: u(26), height: u(20) }}
          >
            <path
              d="M2 10 H22 M15 4 L22 10 L15 16"
              fill="none"
              strokeWidth="2.5"
              strokeLinecap="round"
              strokeLinejoin="round"
              className="stroke-navy/50"
            />
          </svg>
          <div className="flex flex-col items-center" style={{ width: u(68), gap: u(5) }}>
            <svg
              viewBox="0 0 128 128"
              aria-hidden="true"
              className="flex-none"
              style={{ width: u(52), height: u(52) }}
            >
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
    <MacStage label={art.notOpened.label} height={STAGE_HEIGHT}>
      <MacAlert icon={<MacIcon size={32} />} title={art.notOpened.title} width={188}>
        <MacBar width={142} />
        <MacBar width={104} marginBottom={5} />
        <MacButton>{art.trash}</MacButton>
        <MacButton primary highlighted style={{ marginTop: u(3) }}>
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
    <MacStage label={t.label} height={STAGE_HEIGHT}>
      <MacWindow title={t.windowTitle} width={198} titleInset={52} className="bg-settings">
        <div
          className="flex flex-col"
          style={{ gap: u(7), padding: `${u(9)} ${u(9)} ${u(10)}`, fontSize: u(10.5) }}
        >
          <MacBar width={70} />
          <span className="font-semibold" style={{ padding: `0 ${u(2)}` }}>
            {t.security}
          </span>
          <div className="border border-hairline/6 bg-dialog" style={{ borderRadius: u(8) }}>
            <div className="flex items-center" style={{ gap: u(6), padding: u(8) }}>
              <span className="flex-1" style={{ lineHeight: u(13) }}>
                {t.blocked}
              </span>
              <MacButton primary highlighted height={20} paddingX={10}>
                {art.openAnyway}
              </MacButton>
            </div>
            <div className="h-px bg-hairline/7" style={{ marginLeft: u(8) }} />
            <div className="flex items-center justify-between" style={{ gap: u(6), padding: u(8) }}>
              <span style={{ lineHeight: u(13) }}>{t.allowFrom}</span>
              <MacBar width={34} height={12} radius={6} />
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
    <MacStage label={t.label} height={STAGE_HEIGHT} gap={7}>
      <MacAlert
        icon={<MacIcon size={28} />}
        title={t.title}
        width={188}
        gap={4}
        padding={{ top: 10, x: 12, bottom: 10 }}
      >
        <MacBar width={142} />
        <MacBar width={104} marginBottom={4} />
        <MacButton>{art.trash}</MacButton>
        <MacButton primary highlighted style={{ margin: `${u(3)} 0` }}>
          {art.openAnyway}
        </MacButton>
        <MacButton>{art.done}</MacButton>
      </MacAlert>
      <div
        className="mac-pill box-border flex flex-none items-center justify-center rounded-full bg-dialog/97"
        style={{ width: u(188), height: u(28), gap: u(6), fontSize: u(10.5) }}
      >
        <svg
          viewBox="0 0 24 24"
          aria-hidden="true"
          fill="none"
          strokeWidth="1.8"
          strokeLinecap="round"
          className="flex-none stroke-charcoal"
          style={{ width: u(16), height: u(16) }}
        >
          <path d="M5 10a7 7 0 0 1 14 0" />
          <path d="M8 20c-1-2-1.5-4-1.5-6.5a5.5 5.5 0 0 1 11 0c0 2 .3 3.8 1 5.5" />
          <path d="M12 20c-.8-1.8-1-3.5-1-6a1 1 0 0 1 2 0c0 2 .4 3.6 1.4 5" />
        </svg>
        <span className="font-semibold">{t.touchId}</span>
        <span className="text-graphite">{t.or}</span>
        <span
          className="inline-flex items-center rounded-full bg-hairline/7"
          style={{ height: u(16), gap: u(3), padding: `0 ${u(8)}` }}
        >
          {[0, 1, 2, 3, 4, 5].map((dot) => (
            <span
              key={dot}
              className="rounded-full bg-graphite"
              style={{ width: u(4), height: u(4) }}
            />
          ))}
        </span>
      </div>
    </MacStage>
  );
}

/**
 * One step card. The card is the size container of its drawing: `--u` is a design unit, 1.28 px
 * at most and narrower when the card is. `--card-pad`, `--card-gap` and the list's `--row-gap` and
 * `--col-gap` place the chevron in the middle of the space between two cards.
 */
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
  /** The last card of a row in the 2 × 2 grid from 800 px has no chevron after it. */
  endOfRow?: boolean;
}) {
  return (
    <li className="@container relative box-border flex min-w-0 list-none flex-col gap-(--card-gap) rounded-2xl border border-ink/8 bg-card p-(--card-pad) [--card-gap:10px] [--card-pad:14px] [--u:min(1.28px,100cqi_/_230)] min-[800px]:[--card-gap:16px] min-[800px]:[--card-pad:20px]">
      {badge}
      <div className="flex min-w-0">{art}</div>
      <span className="text-[15px] leading-relaxed text-slate">{text}</span>
      {last ? null : (
        <svg
          aria-hidden="true"
          width="28"
          height="28"
          viewBox="0 0 28 28"
          className={`absolute bottom-[calc(-1px_-_var(--row-gap)_/_2_-_14px)] left-1/2 -translate-x-1/2 rotate-90 ${endOfRow ? "min-[800px]:hidden" : ""} min-[800px]:top-[calc(var(--card-pad)_+_26px_+_var(--card-gap)_+_var(--u)_*_120_-_14px)] min-[800px]:right-[calc(-1px_-_var(--col-gap)_/_2_-_14px)] min-[800px]:bottom-auto min-[800px]:left-auto min-[800px]:translate-x-0 min-[800px]:rotate-0`}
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
      className="m-0 mt-2.5 mb-1.5 flex list-none flex-col gap-(--row-gap) p-0 [--col-gap:52px] [--row-gap:52px] min-[800px]:mt-1.5 min-[800px]:mb-1 min-[800px]:grid min-[800px]:grid-cols-2 min-[800px]:gap-x-(--col-gap) min-[800px]:gap-y-8"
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
