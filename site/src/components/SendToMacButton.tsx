import { CopyButton } from "#components/CopyButton";
import { ShareIcon } from "#components/Icons";
import type { Messages } from "#i18n/vi";

/**
 * On a phone, in place of the download: hands the page to the share sheet, where AirDrop and the
 * messaging apps take it to the reader's Mac (docs/internal/Website.md, "Tải về").
 */
export function SendToMacButton({
  messages,
  pageUrl,
  className,
}: {
  messages: Messages;
  pageUrl: string;
  className: string;
}) {
  return (
    <CopyButton
      share={{ title: messages.head.title, url: pageUrl }}
      text={pageUrl}
      copiedLabel={messages.copyLink.copied}
      copiedMessage={messages.copyLink.copied}
      checkSize={18}
      className={`${className} cursor-pointer`}
    >
      <ShareIcon />
      {messages.sendToMac.label}
    </CopyButton>
  );
}
