import { PauseButton } from "#components/PauseButton";
import { Section, SectionHeading } from "#components/SectionHeading";
import { TypingKeyboard } from "#components/TypingKeyboard";
import {
  rowResult,
  tableKeys,
  tableWord,
  typingRows,
  type Layout,
  type Row,
} from "#data/typing-keys";
import { Vni } from "#models/Vni";
import type { SectionProps } from "#sections/context";

const cell = "border-t border-hairline/7 px-4 py-3";

/** The keys of `row` in `layout`, and under them a whole word typed with them. */
function KeysCell({ row, layout }: { row: Row; layout: Layout }) {
  const word = tableWord(row, layout);
  return (
    <td className={`${cell} font-mono max-[640px]:px-2.5`}>
      {tableKeys(row, layout).join(" ") || "—"}
      {word ? (
        <span className="mt-1 block text-sm whitespace-nowrap text-slate max-[640px]:text-[13px]">
          {word.keys} →{" "}
          <span className="font-sans font-semibold text-charcoal">{word.expected}</span>
        </span>
      ) : null}
    </td>
  );
}

/**
 * 5. Telex and VNI: a drawn keyboard with the mark keys lit, then the chart, a real table with one
 * whole word typed per row and layout; the Name column hides on phones.
 */
export function TypingTable({ messages }: SectionProps) {
  const t = messages.typingTable;
  return (
    <Section id="typing-table" className="bg-mist">
      <SectionHeading
        eyebrow={t.eyebrow}
        title={t.title}
        titleTail={t.titleTail}
        lead={t.lead}
        leadWidth="max-w-[680px]"
      />
      <TypingKeyboard messages={messages} />
      <div className="grid grid-cols-1 items-start gap-5 min-[901px]:grid-cols-[minmax(0,1.35fr)_minmax(0,1fr)]">
        <div data-reveal className="overflow-x-auto rounded-3xl border border-ink/8 bg-card">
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
                  <KeysCell row={row} layout="telex" />
                  <KeysCell row={row} layout="vni" />
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <Vni messages={messages} />
      </div>
      <div className="-mt-6 flex justify-end">
        <PauseButton messages={messages} />
      </div>
    </Section>
  );
}
