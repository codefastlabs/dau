import type { ReactNode } from "react";

/** Stroke icon of a "Góp công" card, drawn on a 32 px grid and sized by its container. */
function CardIcon({ children }: { children: ReactNode }) {
  return (
    <svg
      viewBox="0 0 32 32"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className="size-full"
    >
      {children}
    </svg>
  );
}

export function FlagIcon() {
  return (
    <CardIcon>
      <path d="M8 28V5" />
      <path d="M8 6h15l-3.5 5 3.5 5H8" />
    </CardIcon>
  );
}

export function FlaskIcon() {
  return (
    <CardIcon>
      <path d="M12 4h8" />
      <path d="M13.5 4v8.5L6.5 24.5A2.5 2.5 0 0 0 8.7 28h14.6a2.5 2.5 0 0 0 2.2-3.5l-7-12V4" />
      <path d="M10 20h12" />
    </CardIcon>
  );
}

export function CodeIcon() {
  return (
    <CardIcon>
      <path d="M11 9l-7 7 7 7" />
      <path d="M21 9l7 7-7 7" />
      <path d="M18 6l-4 20" />
    </CardIcon>
  );
}

export function StarIcon() {
  return (
    <CardIcon>
      <path d="M16 4l3.6 7.6 8.4 1-6.2 5.7 1.7 8.2L16 22.3 8.5 26.5l1.7-8.2L4 12.6l8.4-1z" />
    </CardIcon>
  );
}

/** Download arrow: the download buttons carry no Apple logo (docs/internal/Website.md). */
export function DownloadIcon() {
  return (
    <svg
      width="18"
      height="18"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M12 4v11" />
      <path d="M7 10.5l5 5 5-5" />
      <path d="M5 20h14" />
    </svg>
  );
}

/** The share arrow of iOS, on the button that sends the page to a Mac. */
export function ShareIcon() {
  return (
    <svg
      width="19"
      height="19"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M12 15V3.5" />
      <path d="M7.5 7.5 12 3l4.5 4.5" />
      <path d="M6 11H5v10h14V11h-1" />
    </svg>
  );
}

export function LinkIcon() {
  return (
    <svg
      width="18"
      height="18"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M10 14a4 4 0 0 0 5.66 0l3-3a4 4 0 0 0-5.66-5.66l-1 1" />
      <path d="M14 10a4 4 0 0 0-5.66 0l-3 3a4 4 0 0 0 5.66 5.66l1-1" />
    </svg>
  );
}

export function CheckIcon({ size = 18 }: { size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 16 16"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M3 8.5l3.2 3.2L13 4.8" />
    </svg>
  );
}
