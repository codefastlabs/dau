// The VietQR payload of the donation card (D39): the NAPAS VietQR profile of the EMVCo
// Merchant-Presented Mode QR specification, built in the browser with no outside service.
// Limits and sources: docs/internal/Website.md, section 10.

/** The account a VietQR code pays into, as the code itself encodes it. */
export interface VietQRAccount {
  /** NAPAS bank identification number (BIN) of the receiving bank. */
  bankBin: string;
  accountNumber: string;
  /** NAPAS service code; QRIBFTTA is a transfer to an account. */
  service: string;
}

export interface Donation {
  /** Whole đồng. Without it the donor types the amount in the banking app. */
  amountVnd?: number;
  /** Text the donor typed for the transfer message; it is normalized before it is encoded. */
  note?: string;
}

/** Tag 54 holds at most 13 characters (EMVCo MPM, Transaction Amount). */
export const maxAmountDigits = 13;

/** Tag 62 sub 08 holds at most 25 characters (EMVCo MPM, Purpose of Transaction). */
export const maxNoteLength = 25;

const napasGuid = "A000000727";
const currencyVnd = "704";
const countryVietnam = "VN";

function field(id: string, value: string): string {
  if (value.length > 99) throw new RangeError(`Field ${id} is longer than 99 characters.`);
  return `${id}${String(value.length).padStart(2, "0")}${value}`;
}

/** CRC-16/CCITT-FALSE (polynomial 0x1021, initial value 0xFFFF) as four uppercase hex digits. */
export function crc16(text: string): string {
  let crc = 0xffff;
  for (let index = 0; index < text.length; index++) {
    crc ^= text.charCodeAt(index) << 8;
    for (let bit = 0; bit < 8; bit++) {
      crc = crc & 0x8000 ? ((crc << 1) ^ 0x1021) & 0xffff : (crc << 1) & 0xffff;
    }
  }
  return crc.toString(16).toUpperCase().padStart(4, "0");
}

/**
 * The transfer message a bank accepts: capital letters, digits and single spaces without
 * accents (the donor's "Nguyễn An" becomes "NGUYEN AN"), at most 25 characters.
 */
export function normalizeNote(raw: string): string {
  return raw
    .normalize("NFD")
    .replace(/\p{Mn}/gu, "")
    .replace(/đ/g, "d")
    .replace(/Đ/g, "D")
    .toUpperCase()
    .replace(/[^A-Z0-9 ]/g, "")
    .replace(/ +/g, " ")
    .trim()
    .slice(0, maxNoteLength)
    .trimEnd();
}

/**
 * The amount in a text field: whole đồng, with "." "," and spaces read as separators ("75.000"
 * and "75,000" are both 75000). Nothing, zero or more than 13 digits is no amount.
 */
export function parseAmount(text: string): number | undefined {
  const digits = text.replace(/[.,\s]/g, "");
  if (!/^\d+$/.test(digits) || digits.length > maxAmountDigits) return undefined;
  const amount = Number(digits);
  return amount > 0 ? amount : undefined;
}

/** Keeps what an amount field may hold: digits (at most 13) and separators. */
export function sanitizeAmountText(text: string): string {
  let digits = 0;
  let kept = "";
  for (const char of text) {
    if (/\d/.test(char)) {
      if (digits === maxAmountDigits) continue;
      digits++;
      kept += char;
    } else if (/[.,\s]/.test(char)) {
      kept += char;
    }
  }
  return kept;
}

/**
 * The payload to encode. Without an amount or a message the code is static (point of
 * initiation 11) and the donor fills both in the banking app; with either it is dynamic (12).
 */
export function buildVietQRPayload(account: VietQRAccount, donation: Donation = {}): string {
  const { amountVnd } = donation;
  if (amountVnd !== undefined && parseAmount(String(amountVnd)) !== amountVnd) {
    throw new RangeError("The amount is a whole number of đồng from 1 to 13 digits.");
  }
  const note = normalizeNote(donation.note ?? "");
  const dynamic = amountVnd !== undefined || note !== "";
  const payload =
    field("00", "01") +
    field("01", dynamic ? "12" : "11") +
    field(
      "38",
      field("00", napasGuid) +
        field("01", field("00", account.bankBin) + field("01", account.accountNumber)) +
        field("02", account.service),
    ) +
    field("53", currencyVnd) +
    (amountVnd === undefined ? "" : field("54", String(amountVnd))) +
    field("58", countryVietnam) +
    (note === "" ? "" : field("62", field("08", note))) +
    "6304";
  return payload + crc16(payload);
}
