import type { CSSProperties, ReactNode } from "react";

/**
 * Pieces of the drawn macOS dialogs and windows in the FAQ and the first-open steps. Text that
 * macOS has not been seen to show is a grey bar, never invented wording (N5).
 */

/** The blue-grey backdrop of one illustration; the label is what screen readers get. */
export function MacStage({
  label,
  children,
  className = "",
}: {
  label: string;
  children: ReactNode;
  className?: string;
}) {
  return (
    <div
      // The drawing is markup, not a picture file, so it takes the image role with a label.
      // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
      role="img"
      aria-label={label}
      className={`flex w-full flex-none flex-col items-center justify-center gap-2 overflow-hidden rounded-xl bg-[linear-gradient(160deg,var(--color-stage-from),var(--color-stage-to))] font-[-apple-system,BlinkMacSystemFont,'SF_Pro_Text','Helvetica_Neue',sans-serif] text-charcoal ${className}`}
    >
      {children}
    </div>
  );
}

/** Width classes that read the two custom properties `widthStyle` sets. */
const WIDTH_CLASS = "w-(--width) min-[1100px]:w-(--wide-width)";

/** A width, and the width from 1100 px (the same one when there is none); a class sets it so the breakpoint can override. */
function widthStyle(width: number, wideWidth: number | undefined): CSSProperties {
  return {
    "--width": `${width}px`,
    "--wide-width": `${wideWidth ?? width}px`,
  } as CSSProperties;
}

/** A placeholder line standing for text whose wording has not been verified. */
export function MacBar({
  width,
  wideWidth,
  dark = false,
}: {
  width: number;
  /** Width from 1100 px, where the first-open drawings are drawn larger. */
  wideWidth?: number;
  dark?: boolean;
}) {
  return (
    <span
      className={`block h-[5px] max-w-full rounded-[3px] ${dark ? "bg-placeholder-dark" : "bg-placeholder"} ${WIDTH_CLASS}`}
      style={widthStyle(width, wideWidth)}
    />
  );
}

/** A pill button of a macOS alert; `highlighted` marks the one the reader should click. */
export function MacButton({
  children,
  primary = false,
  highlighted = false,
  height = 21,
  className = "",
  style,
}: {
  children?: ReactNode;
  primary?: boolean;
  highlighted?: boolean;
  height?: number;
  className?: string;
  style?: CSSProperties;
}) {
  return (
    <span
      className={`box-border flex w-full items-center justify-center rounded-full text-[10.5px] font-medium whitespace-nowrap ${primary ? "bg-system-blue text-snow" : "bg-hairline/7 text-charcoal"} ${highlighted ? "mac-highlight" : ""} ${className}`}
      style={{ height, ...style }}
    >
      {children}
    </span>
  );
}

/** A macOS alert: icon, title and body lines, then its buttons. */
export function MacAlert({
  icon,
  title,
  titleClassName = "text-[11.5px] leading-[14px]",
  width,
  wideWidth,
  className = "",
  children,
}: {
  icon: ReactNode;
  title: string;
  titleClassName?: string;
  width: number;
  wideWidth?: number;
  className?: string;
  children: ReactNode;
}) {
  return (
    <div
      className={`mac-dialog box-border flex max-w-full flex-none flex-col items-center gap-[5px] rounded-[14px] bg-dialog/97 p-3 text-center ${WIDTH_CLASS} ${className}`}
      style={widthStyle(width, wideWidth)}
    >
      {icon}
      <span className={`font-bold text-charcoal ${titleClassName}`}>{title}</span>
      {children}
    </div>
  );
}

/** A macOS window with its three title-bar lights and a centred title. */
export function MacWindow({
  title,
  width,
  wideWidth,
  className = "",
  children,
}: {
  title: string;
  width: number;
  /** Width from 1100 px, where the first-open drawings are drawn larger. */
  wideWidth?: number;
  className?: string;
  children: ReactNode;
}) {
  return (
    <div
      className={`mac-window max-w-full flex-none overflow-hidden rounded-[9px] bg-window ${WIDTH_CLASS} ${className}`}
      style={widthStyle(width, wideWidth)}
    >
      <div
        className={`relative flex h-[22px] items-center bg-titlebar pr-1 pl-[50px] ${wideWidth === undefined ? "" : "min-[1100px]:pl-[60px]"} text-[10.5px] font-semibold whitespace-nowrap text-charcoal/85 shadow-[inset_0_-1px_0_rgb(0_0_0/0.1)]`}
      >
        <span className="absolute top-[7px] left-2 size-2 rounded-full bg-window-close" />
        <span className="absolute top-[7px] left-[21px] size-2 rounded-full bg-window-minimize" />
        <span className="absolute top-[7px] left-[34px] size-2 rounded-full bg-window-zoom" />
        <span className="truncate">{title}</span>
      </div>
      {children}
    </div>
  );
}
