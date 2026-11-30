import type { CSSProperties, ReactNode } from "react";
import { AppIcon } from "#components/AppIcon";

/**
 * Pieces of the drawn macOS dialogs and windows in the FAQ and the first-open steps. Text that
 * macOS has not been seen to show is a grey bar, never invented wording (N5).
 *
 * A drawing is sized in design units. The element that holds the drawing defines `--u` (one design
 * unit as a length), so every drawing scales as one piece; hairlines and the highlight ring stay
 * the same pixel size.
 */

/** A length of `designUnits` design units. */
export function u(designUnits: number): string {
  return `calc(var(--u) * ${designUnits})`;
}

/** The blue-grey backdrop of one illustration; the label is what screen readers get. */
export function MacStage({
  label,
  height,
  gap = 8,
  children,
}: {
  label: string;
  height: number;
  /** Space between the stage's children. */
  gap?: number;
  children: ReactNode;
}) {
  return (
    <div
      // The drawing is markup, not a picture file, so it takes the image role with a label.
      // oxlint-disable-next-line jsx-a11y/prefer-tag-over-role
      role="img"
      aria-label={label}
      className="flex w-full flex-none flex-col items-center justify-center overflow-hidden rounded-xl bg-[linear-gradient(160deg,var(--color-stage-from),var(--color-stage-to))] font-[-apple-system,BlinkMacSystemFont,'SF_Pro_Text','Helvetica_Neue',sans-serif] leading-[normal] text-charcoal"
      style={{ height: u(height), gap: u(gap) }}
    >
      {children}
    </div>
  );
}

/** The Dấu icon drawn `size` design units wide. */
export function MacIcon({ size }: { size: number }) {
  return (
    <span className="block flex-none [&>svg]:size-full" style={{ width: u(size), height: u(size) }}>
      <AppIcon size={size} />
    </span>
  );
}

/** A placeholder line standing for text whose wording has not been verified. */
export function MacBar({
  width,
  height = 5,
  radius = 3,
  marginBottom = 0,
  dark = false,
}: {
  width: number;
  height?: number;
  radius?: number;
  marginBottom?: number;
  dark?: boolean;
}) {
  return (
    <span
      className={`block flex-none ${dark ? "bg-placeholder-dark" : "bg-placeholder"}`}
      style={{
        width: u(width),
        height: u(height),
        borderRadius: u(radius),
        marginBottom: u(marginBottom),
      }}
    />
  );
}

/** A pill button of a macOS alert; `highlighted` marks the one the reader should click. */
export function MacButton({
  children,
  primary = false,
  highlighted = false,
  height = 21,
  fontSize = 10.5,
  paddingX,
  style,
}: {
  children?: ReactNode;
  primary?: boolean;
  highlighted?: boolean;
  height?: number;
  fontSize?: number;
  /** Sizes the button to its label plus this padding instead of the full row. */
  paddingX?: number;
  style?: CSSProperties;
}) {
  const sizing: CSSProperties =
    paddingX === undefined ? {} : { width: "auto", flex: "none", padding: `0 ${u(paddingX)}` };
  return (
    <span
      className={`box-border flex w-full items-center justify-center rounded-full font-medium whitespace-nowrap ${primary ? "bg-system-blue text-snow" : "bg-hairline/7 text-charcoal"} ${highlighted ? "mac-highlight" : ""}`}
      style={{ height: u(height), fontSize: u(fontSize), ...sizing, ...style }}
    >
      {children}
    </span>
  );
}

/** A macOS alert: icon, title and body lines, then its buttons. */
export function MacAlert({
  icon,
  title,
  titleFontSize = 11.5,
  titleLineHeight = 14,
  width,
  gap = 5,
  padding = { top: 12, x: 12, bottom: 12 },
  children,
}: {
  icon: ReactNode;
  title: string;
  titleFontSize?: number;
  titleLineHeight?: number;
  width: number;
  gap?: number;
  padding?: { top: number; x: number; bottom: number };
  children: ReactNode;
}) {
  return (
    <div
      className="mac-dialog box-border flex flex-none flex-col items-center bg-dialog/97 text-center"
      style={{
        width: u(width),
        gap: u(gap),
        borderRadius: u(14),
        padding: `${u(padding.top)} ${u(padding.x)} ${u(padding.bottom)}`,
      }}
    >
      {icon}
      <span
        className="font-bold text-charcoal"
        style={{ fontSize: u(titleFontSize), lineHeight: u(titleLineHeight) }}
      >
        {title}
      </span>
      {children}
    </div>
  );
}

const TRAFFIC_LIGHTS = [
  { left: 8, colour: "bg-window-close" },
  { left: 21, colour: "bg-window-minimize" },
  { left: 34, colour: "bg-window-zoom" },
];

/** A macOS window with its three title-bar lights and a title starting `titleInset` units from the left. */
export function MacWindow({
  title,
  width,
  titleInset = 54,
  className = "",
  children,
}: {
  title: string;
  width: number;
  titleInset?: number;
  className?: string;
  children: ReactNode;
}) {
  return (
    <div
      className={`mac-window flex-none overflow-hidden bg-window ${className}`}
      style={{ width: u(width), borderRadius: u(9) }}
    >
      <div
        className="relative flex items-center bg-titlebar font-semibold whitespace-nowrap text-charcoal/85 shadow-[inset_0_-1px_0_rgb(0_0_0/0.1)]"
        style={{ height: u(22), fontSize: u(10.5) }}
      >
        {TRAFFIC_LIGHTS.map((light) => (
          <span
            key={light.left}
            className={`absolute rounded-full ${light.colour}`}
            style={{ top: u(7), left: u(light.left), width: u(8), height: u(8) }}
          />
        ))}
        <span className="truncate" style={{ marginLeft: u(titleInset) }}>
          {title}
        </span>
      </div>
      {children}
    </div>
  );
}
