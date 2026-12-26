import type { ReactNode } from "react";
import { track } from "#analytics/tracking";
import { CopyButton } from "#components/CopyButton";
import { DownloadIcon, LinkIcon } from "#components/Icons";
import { press } from "#components/press";
import { SendToMacButton } from "#components/SendToMacButton";
import { downloadHref } from "#data/site-data";
import type { SectionProps } from "#sections/context";

interface DownloadButtonProps extends SectionProps {
  /** Classes shared by the three states, so the button keeps its look when it swaps. */
  className: string;
  /** The label on a Mac. */
  children: ReactNode;
}

/**
 * The main button: on a Mac it opens the page that starts the download; on a phone it sends the
 * page to a Mac, on another computer it copies the link (docs/internal/Website.md, "Tải về").
 * All three are in the HTML; styles.css shows one by platform.
 */
export function DownloadButton({
  locale,
  messages,
  pageUrl,
  className,
  children,
}: DownloadButtonProps) {
  return (
    <>
      <a
        href={downloadHref(locale)}
        className={`${className} ${press} non-mac:hidden`}
        onClick={() => track("download_click", { locale })}
      >
        <DownloadIcon />
        {children}
      </a>
      <span className="hidden phone:contents">
        <SendToMacButton messages={messages} pageUrl={pageUrl} className={className} />
      </span>
      <span className="hidden other-computer:contents">
        <CopyButton
          text={pageUrl}
          copiedLabel={messages.copyLink.copied}
          copiedMessage={messages.copyLink.copied}
          checkSize={18}
          className={`${className} cursor-pointer`}
        >
          <LinkIcon />
          {messages.copyLink.label}
        </CopyButton>
      </span>
    </>
  );
}
