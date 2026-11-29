import type { ReactNode } from "react";

/** Renders the `**bold**` runs of a dictionary string as <strong>. */
export function emphasize(text: string): ReactNode[] {
  return text.split("**").map((part, index) =>
    index % 2 === 1 ? (
      <strong key={index} className="text-charcoal">
        {part}
      </strong>
    ) : (
      part
    ),
  );
}
