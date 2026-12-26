import { MacAlert, MacButton, MacIcon, u } from "#components/MacMock";
import type { Messages } from "#i18n/vi";

/** The drawn "Allow “Dấu” to enable “Dấu”?" dialog with macOS's own body text and buttons. */
export function PermissionDialog({ messages }: { messages: Messages }) {
  const t = messages.faq.permissions;
  return (
    <MacAlert
      icon={<MacIcon size={44} />}
      title={t.dialogTitle}
      titleFontSize={13}
      titleLineHeight={17}
      width={260}
      gap={7}
      padding={{ top: 16, x: 14, bottom: 14 }}
    >
      <span
        className="mb-2 text-center text-[#1d1d1f]"
        style={{ fontSize: u(11), lineHeight: u(14) }}
      >
        {t.dialogBody}
      </span>
      <div className="flex w-full" style={{ gap: u(8) }}>
        <MacButton height={26} fontSize={11} paddingX={10}>
          {t.dialogDeny}
        </MacButton>
        <MacButton primary highlighted height={26} fontSize={11} paddingX={10}>
          {t.dialogAllow}
        </MacButton>
      </div>
    </MacAlert>
  );
}
