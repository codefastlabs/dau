import { Section, SectionHeading } from "#components/SectionHeading";
import { TypingKeyboard } from "#components/TypingKeyboard";
import { rowResult, tableKeys, typingRows } from "#data/typing-keys";
import { Vni } from "#models/Vni";
import type { SectionProps } from "#sections/context";

const cell = "border-t border-hairline/7 px-4 py-3";

/**
 * 5. Telex and VNI: a drawn keyboard with the mark keys lit, then the chart, a real table; the
 * Name column hides on phones.
 */
export function TypingTable({ messages }: SectionProps) {
  const t = messages.typingTable;
  return (
    <Section id="typing-table" className="bg-mist">
      <SectionHeading eyebrow={t.eyebrow} title={t.title} lead={t.lead} leadWidth="max-w-[680px]" />
      <TypingKeyboard messages={messages} />
      <div className="grid grid-cols-1 items-start gap-5 min-[901px]:grid-cols-[minmax(0,1.35fr)_minmax(0,1fr)]">
        <div className="overflow-x-auto rounded-3xl border border-ink/8 bg-card">
          <table className="w-full border-collapse text-left text-base text-charcoal">
            <caption className="sr-only">{t.caption}</caption>
            <thead>
              <tr>
                <th scope="col" className="px-4 py-3.5 text-[13px] text-muted">
                  {t.result}
                </th>
                <th scope="col" className="px-4 py-3.5 text-[13px] text-muted max-[640px]:hidden">
                  {t.name}
                </th>
                <th scope="col" className="px-4 py-3.5 text-[13px] text-muted">
                  {t.telex}
                </th>
                <th scope="col" className="px-4 py-3.5 text-[13px] text-muted">
                  {t.vni}
                </th>
              </tr>
            </thead>
            <tbody>
              {typingRows.map((row) => (
                <tr key={row.name}>
                  <td className={`${cell} text-xl font-bold`}>{rowResult(row)}</td>
                  <td className={`${cell} text-slate max-[640px]:hidden`}>{t.rows[row.name]}</td>
                  <td className={`${cell} font-mono`}>{tableKeys(row, "telex").join(" ")}</td>
                  <td className={`${cell} font-mono`}>{tableKeys(row, "vni").join(" ") || "—"}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <Vni messages={messages} />
      </div>
    </Section>
  );
}
