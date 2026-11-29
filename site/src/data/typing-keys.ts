// The keys of the typing table, shared by the table and the drawn keyboard above it. Both read
// the rows below and typing-examples.json, so what the keyboard lights up is what the table lists.

import { typingExample } from "#data/examples";
import type { Messages } from "#i18n/vi";

export type Layout = "telex" | "vni";
export type RowName = keyof Messages["typingTable"]["rows"];
/** Tone marks, the marks that change a letter (circumflex, breve, horn, đ), or removing a tone. */
export type KeyRole = "tone" | "mark" | "remove";

// Each row's result and keys come from typing-examples.json; some rows group several examples
// (â ê ô, ơ ư). A row shows either the whole key sequence (aa, dd) or only the mark key typed
// after the vowel (s, 1).
type Shown = "whole" | "markKey";

export interface Row {
  name: RowName;
  role: KeyRole;
  telex: string[];
  telexShown: Shown;
  vni: string[];
}

export const typingRows: Row[] = [
  {
    name: "sac",
    role: "tone",
    telex: ["table-telex-sac"],
    telexShown: "markKey",
    vni: ["table-vni-sac"],
  },
  {
    name: "huyen",
    role: "tone",
    telex: ["table-telex-huyen"],
    telexShown: "markKey",
    vni: ["table-vni-huyen"],
  },
  {
    name: "hoi",
    role: "tone",
    telex: ["table-telex-hoi"],
    telexShown: "markKey",
    vni: ["table-vni-hoi"],
  },
  {
    name: "nga",
    role: "tone",
    telex: ["table-telex-nga"],
    telexShown: "markKey",
    vni: ["table-vni-nga"],
  },
  {
    name: "nang",
    role: "tone",
    telex: ["table-telex-nang"],
    telexShown: "markKey",
    vni: ["table-vni-nang"],
  },
  {
    name: "circumflex",
    role: "mark",
    telex: ["table-telex-circumflex-a", "table-telex-circumflex-e", "table-telex-circumflex-o"],
    telexShown: "whole",
    vni: ["table-vni-circumflex"],
  },
  {
    name: "breve",
    role: "mark",
    telex: ["table-telex-breve"],
    telexShown: "whole",
    vni: ["table-vni-breve"],
  },
  {
    name: "horn",
    role: "mark",
    telex: ["table-telex-horn-o", "table-telex-horn-u"],
    telexShown: "whole",
    vni: ["table-vni-horn-o", "table-vni-horn-u"],
  },
  {
    name: "wAlone",
    role: "mark",
    telex: ["table-telex-w-alone"],
    telexShown: "whole",
    vni: [],
  },
  {
    name: "dStroke",
    role: "mark",
    telex: ["table-telex-d-stroke"],
    telexShown: "whole",
    vni: ["table-vni-d-stroke"],
  },
  {
    name: "removeMark",
    role: "remove",
    telex: ["table-telex-remove-mark"],
    telexShown: "markKey",
    vni: ["table-vni-remove-mark"],
  },
];

/** The key that carries the mark: the last one typed (s in "as", w in "aw", 5 in "a5"). */
export const markKey = (keys: string) => keys.slice(-1);

function exampleIds(row: Row, layout: Layout): string[] {
  return layout === "telex" ? row.telex : row.vni;
}

/** What the table's key cell shows for `row`; ơ and ư share the VNI digit 7, shown once. */
export function tableKeys(row: Row, layout: Layout): string[] {
  const keys = exampleIds(row, layout).map((id) => typingExample(id).keys);
  if (layout === "vni") return [...new Set(keys.map(markKey))];
  return keys.map((typed) => (row.telexShown === "whole" ? typed : markKey(typed)));
}

/** The text the table's result cell shows for `row`. */
export function rowResult(row: Row): string {
  return row.telex.map((id) => typingExample(id).expected).join(" ");
}

/** A key of the keyboard that carries a mark, with the rows it appears in and what it produces. */
export interface Highlight {
  key: string;
  role: KeyRole;
  rows: RowName[];
  /** The distinct letters the key produces, in table order. */
  results: string[];
}

function addTo(found: Highlight, row: Row, expected: string) {
  if (found.role !== row.role) throw new Error(`key "${found.key}" has two roles`);
  if (!found.rows.includes(row.name)) found.rows.push(row.name);
  if (!found.results.includes(expected)) found.results.push(expected);
}

/** The keys to light up on the keyboard for `layout`, in table order. */
export function highlights(layout: Layout): Highlight[] {
  const byKey = new Map<string, Highlight>();
  for (const row of typingRows) {
    for (const id of exampleIds(row, layout)) {
      const example = typingExample(id);
      const key = markKey(example.keys);
      const found = byKey.get(key);
      if (found) addTo(found, row, example.expected);
      else byKey.set(key, { key, role: row.role, rows: [row.name], results: [example.expected] });
    }
  }
  return [...byKey.values()];
}

/** One chip of the legend: the keys typed and what they do. Doubled Telex letters (aa) show whole. */
export interface Chip extends Highlight {
  /** True for the Telex w typed on its own, which is not the w typed after a vowel. */
  standalone: boolean;
}

const isDoubled = (keys: string) => keys.length === 2 && keys[0] === keys[1];

/** The legend chips for `layout`: doubled letters first, then single keys; VNI in digit order. */
export function legendChips(layout: Layout): Chip[] {
  const chips = new Map<string, Chip>();
  for (const row of typingRows) {
    for (const id of exampleIds(row, layout)) {
      const example = typingExample(id);
      const key = isDoubled(example.keys) ? example.keys : markKey(example.keys);
      const standalone = row.name === "wAlone";
      const chipId = `${key}|${standalone}`;
      const found = chips.get(chipId);
      if (found) addTo(found, row, example.expected);
      else {
        chips.set(chipId, {
          key,
          role: row.role,
          rows: [row.name],
          results: [example.expected],
          standalone,
        });
      }
    }
  }
  const byDigit = (a: Chip, b: Chip) => (layout === "vni" ? a.key.localeCompare(b.key) : 0);
  return [...chips.values()].sort((a, b) => b.key.length - a.key.length || byDigit(a, b));
}

/** A key of the drawn Mac keyboard; `flex` is its width relative to a letter key. */
export interface Cap {
  label: string;
  flex: number;
  /** A modifier or word key (tab, return): drawn smaller. */
  word?: boolean;
}

const caps = (labels: string): Cap[] => [...labels].map((label) => ({ label, flex: 1 }));

export const keyboardRows: Cap[][] = [
  [...caps("`1234567890-="), { label: "⌫", flex: 2 }],
  [{ label: "tab", flex: 1.5, word: true }, ...caps("qwertyuiop[]"), { label: "\\", flex: 1.5 }],
  [
    { label: "caps", flex: 1.75, word: true },
    ...caps("asdfghjkl;'"),
    { label: "return", flex: 2.25, word: true },
  ],
  [{ label: "⇧", flex: 2.25 }, ...caps("zxcvbnm,./"), { label: "⇧", flex: 2.75 }],
  [
    { label: "⌃", flex: 1.25 },
    { label: "⌥", flex: 1.25 },
    { label: "⌘", flex: 1.5 },
    { label: "", flex: 8.25, word: true },
    { label: "⌘", flex: 1.5 },
    { label: "⌥", flex: 1.25 },
  ],
];
