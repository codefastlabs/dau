import { AppIcon } from "#components/AppIcon";
import type { ReactNode } from "react";
import type { Messages } from "#i18n/vi";

/** A stroke icon for the Ink band; a `strike` path in it is the Paper stroke across it that says "no". */
function Icon({ size = 24, children }: { size?: number; children: ReactNode }) {
  return (
    <svg
      aria-hidden="true"
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      className="flex-none text-ink-pale"
    >
      {children}
    </svg>
  );
}

const globe = (
  <>
    <circle cx="12" cy="12" r="9" />
    <path d="M3 12h18" />
    <path d="M12 3c3 3 3 15 0 18" />
    <path d="M12 3c-3 3-3 15 0 18" />
  </>
);

const cloudDown = (
  <>
    <path d="M7 17a4 4 0 0 1-.5-7.97A6 6 0 0 1 18 9.5 4 4 0 0 1 17.5 17" />
    <path d="M12 11v9" />
    <path d="M8.5 16.5l3.5 3.5 3.5-3.5" />
  </>
);

const code = (
  <>
    <path d="M8 7l-5 5 5 5" />
    <path d="M16 7l5 5-5 5" />
    <path d="M14 4l-4 16" />
  </>
);

const eye = (
  <>
    <path d="M3 12s3.5-6 9-6 9 6 9 6-3.5 6-9 6-9-6-9-6z" />
    <circle cx="12" cy="12" r="2.5" />
  </>
);

const strike = (d: string, width = 2) => (
  <path d={d} className="stroke-cream" strokeWidth={width} />
);

/** The page-wide icons: one per fact, drawn the same way. */
export const icons = {
  networkBlocked: (
    <Icon>
      {globe}
      {strike("M5 5l14 14")}
    </Icon>
  ),
  sandbox: (
    <Icon>
      <rect x="3.5" y="3.5" width="17" height="17" rx="3" strokeDasharray="3 3" />
      <rect x="9" y="9" width="6" height="6" rx="1" />
    </Icon>
  ),
  noLog: (
    <Icon>
      {eye}
      {strike("M4 4l16 16")}
    </Icon>
  ),
  updates: <Icon>{cloudDown}</Icon>,
  bundledList: (
    <Icon>
      <path d="M12 3l8 4v10l-8 4-8-4V7z" />
      <path d="M4 7l8 4 8-4" />
      <path d="M12 11v10" />
    </Icon>
  ),
  report: (
    <Icon>
      <path d="M5 21V4" />
      <path d="M5 4h12l-2.5 4 2.5 4H5" />
    </Icon>
  ),
  noTelemetry: (
    <Icon>
      <path d="M5 20v-7" />
      <path d="M12 20V6" />
      <path d="M19 20v-4" />
      {strike("M3 3l18 18")}
    </Icon>
  ),
  source: <Icon>{code}</Icon>,
  viewsOnly: <Icon>{eye}</Icon>,
};

/** One fact: an icon and a short line, on a band a shade lighter than the page. */
export function FactRow({ icon, children }: { icon: ReactNode; children: ReactNode }) {
  return (
    <div className="flex items-center gap-3.5 rounded-xl border border-cream/22 bg-cream/8 px-4 py-3 text-[clamp(16px,1.33vw,17px)] leading-[1.45] text-cream">
      {icon}
      <span className="min-w-0">{children}</span>
    </div>
  );
}

function Part({
  icon,
  title,
  subtitle,
  className,
  children,
}: {
  icon: ReactNode;
  title: string;
  subtitle: string;
  className: string;
  children: ReactNode;
}) {
  return (
    <div
      className={`flex min-w-0 flex-col gap-2.5 rounded-[18px] border border-cream/30 p-[18px] min-[900px]:p-6 ${className}`}
    >
      <div className="mb-1 flex items-center gap-3.5">
        {icon}
        <h3 className="m-0 text-[clamp(20px,1.9vw,24px)] leading-[1.3] font-extrabold text-cream">
          {title}
          <span className="block text-sm leading-5 font-normal text-cream/75">{subtitle}</span>
        </h3>
      </div>
      {children}
    </div>
  );
}

/** A place the diagram points at, in a box of its own. */
function Place({
  className,
  icon,
  children,
}: {
  className?: string;
  icon: ReactNode;
  children: ReactNode;
}) {
  return (
    <div
      className={`flex h-20 w-[220px] items-center justify-center gap-2.5 self-center rounded-[14px] border-[1.5px] border-cream/50 bg-cream/8 text-lg font-bold text-cream ${className ?? ""}`}
    >
      {icon}
      {children}
    </div>
  );
}

const arrowHead = (
  <svg aria-hidden="true" width="10" height="10" viewBox="0 0 10 10" className="flex-none">
    <path d="M1 0 L9 5 L1 10 Z" className="fill-ink-pale" />
  </svg>
);

/**
 * An arrow between the two parts of Dấu: horizontal side by side, vertical when stacked.
 * `back` points the other way.
 */
function Arrow({ label, back = false }: { label: string; back?: boolean }) {
  return (
    <div
      // Drawn in markup, not a picture file, so it takes the image role with a label.
      // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
      role="img"
      aria-label={label}
      className={`flex h-14 items-center min-[900px]:h-2.5 min-[900px]:w-full ${back ? "flex-col-reverse min-[900px]:flex-row-reverse" : "flex-col min-[900px]:flex-row"}`}
    >
      <div className="w-0.5 flex-1 rounded-full bg-ink-pale min-[900px]:h-0.5 min-[900px]:w-auto" />
      <div
        className={`flex ${back ? "-rotate-90 min-[900px]:rotate-180" : "rotate-90 min-[900px]:rotate-0"}`}
      >
        {arrowHead}
      </div>
    </div>
  );
}

/** What links a part of Dấu to the outside, drawn between the part and the place it points to. */
function Connector({
  label,
  blocked = false,
  alt,
  arrowLabel,
  labelSide,
}: {
  label: string;
  blocked?: boolean;
  /** Name of the "blocked" badge. */
  alt?: string;
  /** Name of the arrow, when the connector is one. */
  arrowLabel?: string;
  labelSide: "right" | "left-on-desktop";
}) {
  return (
    <div
      data-play
      role={arrowLabel ? "img" : undefined}
      aria-label={arrowLabel}
      className="relative flex h-20 items-center justify-center"
    >
      {blocked ? (
        <div className="line-stopped relative h-full w-0 border-l-2 border-dashed border-ink-pale" />
      ) : (
        <div className="line-passes flex h-full origin-top flex-col items-center">
          <div className="w-0.5 flex-1 rounded-full bg-ink-pale" />
          <div className="rotate-90">{arrowHead}</div>
        </div>
      )}
      {blocked ? (
        <div
          // Drawn in markup, not a picture file, so it takes the image role with a label.
          // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
          role="img"
          aria-label={alt}
          className="stop-sign absolute flex h-7 w-7 items-center justify-center rounded-full border-2 border-cream bg-navy"
        >
          <svg
            aria-hidden="true"
            width="12"
            height="12"
            viewBox="0 0 12 12"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            className="text-cream"
          >
            <path d="M2 2l8 8M10 2l-8 8" />
          </svg>
        </div>
      ) : null}
      <span
        className={`${blocked ? "stop-label" : ""} absolute w-[min(240px,calc(50%-30px))] text-[13px] leading-4 font-semibold text-cream ${labelSide === "right" ? "left-[calc(50%+24px)]" : "left-[calc(50%+24px)] min-[900px]:right-[calc(50%+24px)] min-[900px]:left-auto min-[900px]:text-right"}`}
      >
        {label}
      </span>
    </div>
  );
}

/**
 * The two parts of Dấu: the input method, which gets every key and has no network, and the app,
 * whose only way out is the update check (N2, D8). Side by side with the places they reach
 * underneath, stacked on a phone with the Internet on top.
 */
export function Privacy({ messages }: { messages: Messages }) {
  const t = messages.privacy;
  return (
    <div className="grid grid-cols-1 min-[900px]:grid-cols-[minmax(0,1fr)_minmax(200px,0.6fr)_minmax(0,1fr)]">
      <div className="flex flex-col-reverse min-[900px]:col-start-1 min-[900px]:row-start-2 min-[900px]:flex-col">
        <Connector label={t.blockedLabel} blocked alt={t.blockedAlt} labelSide="right" />
        <Place
          icon={
            <Icon size={32}>
              <path d="M7 18a4 4 0 0 1-.5-7.97A6 6 0 0 1 18 9.5 4.25 4.25 0 0 1 17.5 18z" />
              {strike("M4 4l16 16", 2.4)}
            </Icon>
          }
        >
          <span>{t.internet}</span>
        </Place>
      </div>
      <Part
        className="min-[900px]:col-start-1 min-[900px]:row-start-1"
        title={t.inputMethodTitle}
        subtitle={t.inputMethodSubtitle}
        icon={
          <Icon size={40}>
            <rect x="5" y="11" width="14" height="10" rx="2" />
            <path d="M8 11V8a4 4 0 0 1 8 0v3" />
            <path d="M12 15v2" />
          </Icon>
        }
      >
        <FactRow icon={icons.networkBlocked}>{t.inputMethodNetwork}</FactRow>
        <FactRow icon={icons.sandbox}>{t.inputMethodSandbox}</FactRow>
        <FactRow icon={icons.noLog}>{t.inputMethodLog}</FactRow>
      </Part>
      <div className="flex items-center justify-center gap-4 px-2 py-5 min-[900px]:col-start-2 min-[900px]:row-start-1 min-[900px]:flex-col min-[900px]:gap-3 min-[900px]:px-5 min-[900px]:py-0">
        <div className="order-1 flex gap-3 min-[900px]:w-full min-[900px]:flex-col min-[900px]:gap-6">
          <Arrow label={t.settingsForward} />
          <Arrow label={t.settingsBack} back />
        </div>
        <div className="order-2 flex w-[210px] flex-col gap-0.5 text-[13px] leading-4 text-cream/85 min-[900px]:contents">
          <span className="font-semibold text-cream min-[900px]:order-0 min-[900px]:text-center">
            {t.settingsLead}
          </span>
          <span className="min-[900px]:order-2 min-[900px]:text-center">{t.settingsText}</span>
        </div>
      </div>
      <Part
        className="min-[900px]:col-start-3 min-[900px]:row-start-1"
        title={t.appTitle}
        subtitle={t.appSubtitle}
        icon={<AppIcon size={40} outlined />}
      >
        <FactRow icon={icons.updates}>{t.appNetwork}</FactRow>
        <FactRow icon={icons.bundledList}>{t.appList}</FactRow>
        <FactRow icon={icons.report}>{t.appReports}</FactRow>
        <FactRow icon={icons.noTelemetry}>{t.appTelemetry}</FactRow>
      </Part>
      <div className="flex flex-col min-[900px]:col-start-3 min-[900px]:row-start-2">
        <Connector label={t.updatesLabel} arrowLabel={t.updatesArrow} labelSide="left-on-desktop" />
        <Place icon={<Icon size={32}>{cloudDown}</Icon>}>
          <span>{t.updates}</span>
        </Place>
      </div>
    </div>
  );
}
