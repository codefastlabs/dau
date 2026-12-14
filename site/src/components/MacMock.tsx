import type { ReactNode } from "react";
import { AppIcon } from "#components/AppIcon";

/**
 * Pieces of the drawn macOS dialog in the FAQ. Its text is macOS's own, from
 * docs/internal/research/InputMethodInstall.md section 2.1.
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
  paddingX = 0,
}: {
  children?: ReactNode;
  primary?: boolean;
  highlighted?: boolean;
  height?: number;
  fontSize?: number;
  paddingX?: number;
}) {
  return (
    <span
      className={`box-border flex w-full items-center justify-center rounded-full font-medium whitespace-nowrap ${primary ? "bg-system-blue text-snow" : "bg-hairline/7 text-charcoal"} ${highlighted ? "mac-highlight" : ""}`}
      style={{ height: u(height), fontSize: u(fontSize), paddingInline: u(paddingX) }}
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
