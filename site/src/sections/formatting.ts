import type { HeavyLoad } from "#data/site-data";
import { format, type Locale } from "#i18n/locale";
import type { Messages } from "#i18n/vi";

// A calendar day written in the data files stays that day, and a build's publication time reads as
// the day it was in Vietnam, as the seasonal theme does (docs/internal/Website.md, section 9).
// A fixed zone keeps the prerendered text and the hydrated text the same wherever the reader is.
const dateFormats: Record<Locale, Intl.DateTimeFormatOptions> = {
  vi: { day: "2-digit", month: "2-digit", year: "numeric", timeZone: "Asia/Ho_Chi_Minh" },
  en: { day: "numeric", month: "long", year: "numeric", timeZone: "Asia/Ho_Chi_Minh" },
};

/** A `YYYY-MM-DD` day or a `Date`, as the language writes dates. */
export function formatDate(day: string | Date, locale: Locale): string {
  const date = typeof day === "string" ? new Date(`${day}T00:00:00Z`) : day;
  return new Intl.DateTimeFormat(locale === "vi" ? "vi-VN" : "en-US", dateFormats[locale]).format(
    date,
  );
}

export function machineLabel(load: HeavyLoad, messages: Messages): string {
  return format(messages.measured.machine, { chip: load.machine, macOS: load.macOS });
}

/** Size in MB as Finder counts it (a million bytes), one decimal. */
export function formatMegabytes(bytes: number, locale: Locale): string {
  return (bytes / 1_000_000).toLocaleString(locale, { maximumFractionDigits: 1 });
}
