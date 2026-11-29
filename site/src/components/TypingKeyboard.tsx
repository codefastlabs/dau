import {
  highlights,
  keyboardRows,
  legendChips,
  type Chip,
  type Highlight,
  type KeyRole,
  type Layout,
} from "#data/typing-keys";
import type { Messages } from "#i18n/vi";
import { useState } from "react";

type T = Messages["typingTable"];

const layouts: { layout: Layout; label: keyof Pick<T, "telex" | "vni"> }[] = [
  { layout: "telex", label: "telex" },
  { layout: "vni", label: "vni" },
];

// Tone keys are solid Ink, mark keys pale Ink, the remove key outlined: they differ in form as
// well as colour, so the keyboard does not rest on colour alone (D25).
const lit: Record<KeyRole, string> = {
  tone: "border-action bg-action text-on-action shadow-[0_2px_0_color-mix(in_srgb,var(--color-action)_70%,var(--color-black))]",
  mark: "border-ink-edge bg-ink-pale text-navy shadow-[0_2px_0_var(--color-ink-edge)]",
  remove: "border-2 border-ink bg-keycap text-ink shadow-[0_2px_0_var(--color-ink)]",
};
const unlit =
  "border-ink/16 bg-keycap shadow-[0_2px_0_color-mix(in_srgb,var(--color-ink)_16%,transparent)]";
// A word key (tab, caps, return) is set smaller and, when unlit, muted, like a real keycap legend.
const letterKey = "text-[20px] font-semibold max-[640px]:text-[13px]";
const wordKey = "text-[13px] font-medium max-[640px]:text-[8px]";

const swatch: Record<KeyRole, string> = {
  tone: "bg-ink",
  mark: "border border-ink-edge bg-ink-pale",
  remove: "border-2 border-ink bg-card",
};
const chipKey: Record<KeyRole, string> = {
  tone: "bg-action text-on-action",
  mark: "bg-ink-pale text-navy",
  remove: "border-[1.5px] border-ink bg-card text-ink",
};

/** The small caption under a lit key: what it does, in the words of the legend. */
function keyCaption(t: T["keyboard"], layout: Layout, light: Highlight): string {
  const [first] = light.rows;
  if (light.role === "tone" && first && first in t.tones)
    return t.tones[first as keyof T["keyboard"]["tones"]];
  if (light.role === "remove") return t.removeKey;
  if (layout === "vni" && first && first in t.marks)
    return t.marks[first as keyof T["keyboard"]["marks"]];
  return light.results.join(" ");
}

function chipText(t: T["keyboard"], layout: Layout, chip: Chip): string {
  const [first] = chip.rows;
  if (chip.role === "tone" && first && first in t.tones)
    return t.tones[first as keyof T["keyboard"]["tones"]];
  if (chip.role === "remove") return t.removeChip;
  if (chip.standalone) return `${t.standalone} → ${chip.results.join(", ")}`;
  if (layout === "vni" && first && first in t.marks)
    return t.marks[first as keyof T["keyboard"]["marks"]];
  return `→ ${chip.results.join(", ")}`;
}

function Keyboard({ t, layout }: { t: T["keyboard"]; layout: Layout }) {
  const lights = new Map(highlights(layout).map((light) => [light.key, light]));
  return (
    <div
      aria-hidden="true"
      className="flex flex-col gap-(--g) rounded-[18px] border border-ink/10 bg-keyboard p-3.5 [--g:6px] [--kh:62px] max-[640px]:rounded-[10px] max-[640px]:p-1.5 max-[640px]:[--g:3px] max-[640px]:[--kh:34px]"
    >
      {keyboardRows.map((row, index) => (
        <div key={index} className="flex gap-(--g)">
          {row.map((cap, position) => {
            const light = cap.word ? undefined : lights.get(cap.label);
            return (
              <span
                key={position}
                style={{ flex: `${cap.flex} 1 0` }}
                className={`box-border flex h-(--kh) min-w-0 flex-col items-center justify-center rounded-[9px] border leading-[1.05] whitespace-nowrap max-[640px]:rounded-[5px] max-[640px]:shadow-none ${
                  cap.word ? wordKey : letterKey
                } ${light ? lit[light.role] : `${unlit} ${cap.word ? "text-muted" : "text-charcoal"}`}`}
              >
                {cap.label}
                {light ? (
                  <span className="mt-[3px] text-[11px] font-semibold max-[900px]:hidden">
                    {keyCaption(t, layout, light)}
                  </span>
                ) : null}
              </span>
            );
          })}
        </div>
      ))}
    </div>
  );
}

function Legend({
  t,
  layout,
  removeTitle,
}: {
  t: T["keyboard"];
  layout: Layout;
  removeTitle: string;
}) {
  const chips = legendChips(layout);
  const groups: { role: KeyRole; title: string }[] = [
    { role: "tone", title: t.tonesLegend },
    { role: "remove", title: removeTitle },
    { role: "mark", title: t.marksLegend },
  ];
  return (
    <div className="grid grid-cols-3 gap-x-7 gap-y-5 max-[640px]:grid-cols-1 max-[640px]:gap-y-3.5">
      {groups.map(({ role, title }) => (
        <div key={role} className="flex min-w-0 flex-col gap-2.5">
          <div className="flex items-center gap-2.5 text-[15px] font-bold text-charcoal">
            <span
              aria-hidden="true"
              className={`h-4 w-[22px] flex-none rounded-[5px] ${swatch[role]}`}
            />
            {title}
          </div>
          <ul className="m-0 flex list-none flex-wrap gap-2 p-0">
            {chips
              .filter((chip) => chip.role === role)
              .map((chip) => (
                <li
                  key={`${chip.key}-${chip.standalone}`}
                  className="inline-flex h-[30px] items-center gap-[7px] rounded-full border border-ink/10 bg-linen pr-2.5 pl-1 text-sm whitespace-nowrap text-iron"
                >
                  <span
                    className={`inline-flex h-[22px] min-w-[22px] items-center justify-center rounded-md px-1.5 font-mono text-sm font-bold ${chipKey[role]}`}
                  >
                    {chip.key}
                  </span>
                  {chipText(t, layout, chip)}
                </li>
              ))}
          </ul>
        </div>
      ))}
    </div>
  );
}

/**
 * A drawn Mac keyboard with the keys that carry marks lit, and a Telex or VNI toggle. The keys
 * are for looking at (aria-hidden); the legend below says what each one does. Without script
 * the page shows Telex.
 */
export function TypingKeyboard({ messages }: { messages: Messages }) {
  const t = messages.typingTable;
  const [layout, setLayout] = useState<Layout>("telex");
  return (
    <div className="flex flex-col gap-[22px] rounded-3xl border border-ink/8 bg-card px-8 pt-7 pb-8 max-[640px]:gap-4 max-[640px]:rounded-[20px] max-[640px]:px-3 max-[640px]:pt-4 max-[640px]:pb-5">
      <fieldset className="m-0 inline-flex min-w-0 gap-0.5 self-start rounded-full border-0 bg-ink/8 p-[3px]">
        <legend className="sr-only">{t.keyboard.layoutLabel}</legend>
        {layouts.map((option) => (
          <button
            key={option.layout}
            type="button"
            aria-pressed={layout === option.layout}
            onClick={() => setLayout(option.layout)}
            className="inline-flex h-9 cursor-pointer items-center justify-center rounded-full border-0 bg-transparent px-[22px] text-[15px] font-semibold text-ink aria-pressed:bg-action aria-pressed:font-bold aria-pressed:text-on-action"
          >
            {t[option.label]}
          </button>
        ))}
      </fieldset>
      <Keyboard t={t.keyboard} layout={layout} />
      <Legend t={t.keyboard} layout={layout} removeTitle={t.rows.removeMark} />
    </div>
  );
}
