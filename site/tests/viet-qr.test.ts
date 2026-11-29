import assert from "node:assert/strict";
import { test } from "vitest";
import distribution from "#data/distribution.json" with { type: "json" };
import {
  buildVietQRPayload,
  crc16,
  maxAmountDigits,
  maxNoteLength,
  normalizeNote,
  parseAmount,
  sanitizeAmountText,
} from "#data/viet-qr";

const account = distribution.vietQR;

/** The code the page showed as a static picture before the donor could choose an amount. */
const staticPayload =
  "00020101021138560010A0000007270126000697041501121038846498320208QRIBFTTA53037045802VN6304A676";

/** Splits a payload into its top-level fields, checking every length on the way. */
function fields(payload: string): [string, string][] {
  const result: [string, string][] = [];
  for (let at = 0; at < payload.length;) {
    const length = Number(payload.slice(at + 2, at + 4));
    assert.ok(Number.isInteger(length), `no length at ${at}`);
    result.push([payload.slice(at, at + 2), payload.slice(at + 4, at + 4 + length)]);
    at += 4 + length;
  }
  return result;
}

test("CRC-16/CCITT-FALSE matches its published check value", () => {
  assert.equal(crc16("123456789"), "29B1");
});

test("the account fields reproduce the static payload byte for byte, CRC A676 included", () => {
  assert.equal(buildVietQRPayload(account), staticPayload);
});

test("an amount makes the code dynamic and adds tag 54 before the country", () => {
  const payload = buildVietQRPayload(account, { amountVnd: 50_000 });
  assert.deepEqual(
    fields(payload).map(([id]) => id),
    ["00", "01", "38", "53", "54", "58", "63"],
  );
  assert.equal(fields(payload).find(([id]) => id === "01")?.[1], "12");
  assert.equal(fields(payload).find(([id]) => id === "54")?.[1], "50000");
});

test("a message goes in tag 62 sub 08, after the country", () => {
  const payload = buildVietQRPayload(account, { note: "Nguyễn An" });
  const all = fields(payload);
  assert.deepEqual(
    all.map(([id]) => id),
    ["00", "01", "38", "53", "58", "62", "63"],
  );
  assert.equal(all.find(([id]) => id === "62")?.[1], "0809NGUYEN AN");
  assert.equal(all.find(([id]) => id === "01")?.[1], "12");
});

test("amount and message together", () => {
  const payload = buildVietQRPayload(account, { amountVnd: 50_000, note: "NGUYEN AN" });
  assert.ok(payload.includes("540550000"));
  assert.ok(payload.includes("62130809NGUYEN AN"));
  assert.match(payload, /6304[0-9A-F]{4}$/);
});

test("the CRC covers every character before it, 6304 included", () => {
  for (const donation of [{}, { amountVnd: 1 }, { note: "AN" }, { amountVnd: 20_000, note: "A" }]) {
    const payload = buildVietQRPayload(account, donation);
    assert.equal(crc16(payload.slice(0, -4)), payload.slice(-4));
  }
});

test("a message that normalizes to nothing adds no tag 62 and no dynamic mark", () => {
  assert.equal(buildVietQRPayload(account, { note: " !? " }), staticPayload);
});

test("accents, đ, case, symbols and runs of spaces are normalized", () => {
  assert.equal(normalizeNote("Nguyễn Văn Đức"), "NGUYEN VAN DUC");
  assert.equal(normalizeNote("đặng  thị   hồng"), "DANG THI HONG");
  assert.equal(normalizeNote("  an&bình_2!  "), "ANBINH2");
  assert.equal(normalizeNote("Nguyễn An"), "NGUYEN AN");
  assert.equal(normalizeNote("你好"), "");
});

test("a message is cut at 25 characters without a trailing space", () => {
  assert.equal(maxNoteLength, 25);
  const note = normalizeNote("Nguyễn Thị Minh Khai Trần Văn");
  assert.equal(note, "NGUYEN THI MINH KHAI TRAN");
  assert.equal(normalizeNote("a".repeat(30)).length, 25);
  assert.equal(normalizeNote("a".repeat(24) + " b"), "A".repeat(24));
});

test("amounts read both separator styles as whole đồng", () => {
  assert.equal(parseAmount("75.000"), 75_000);
  assert.equal(parseAmount("75,000"), 75_000);
  assert.equal(parseAmount("1 250 000"), 1_250_000);
  assert.equal(parseAmount("50000"), 50_000);
});

test("no amount, zero, letters and over 13 digits are no amount", () => {
  assert.equal(parseAmount(""), undefined);
  assert.equal(parseAmount("0"), undefined);
  assert.equal(parseAmount("000"), undefined);
  assert.equal(parseAmount("12a"), undefined);
  assert.equal(parseAmount("-5"), undefined);
  assert.equal(maxAmountDigits, 13);
  assert.equal(parseAmount("9".repeat(13)), 9_999_999_999_999);
  assert.equal(parseAmount("1" + "0".repeat(13)), undefined);
});

test("the amount field keeps digits and separators, at most 13 digits", () => {
  assert.equal(sanitizeAmountText("7a5.0b00 ₫"), "75.000 ");
  assert.equal(sanitizeAmountText("1".repeat(20)), "1".repeat(13));
  assert.equal(sanitizeAmountText("12345678901234,5"), "1234567890123,");
});

test("an invalid amount cannot be encoded", () => {
  assert.throws(() => buildVietQRPayload(account, { amountVnd: 0 }), RangeError);
  assert.throws(() => buildVietQRPayload(account, { amountVnd: 1.5 }), RangeError);
  assert.throws(() => buildVietQRPayload(account, { amountVnd: 10 ** 13 }), RangeError);
});

test("the longest amount and message stay inside the field limits", () => {
  const payload = buildVietQRPayload(account, {
    amountVnd: 9_999_999_999_999,
    note: "A".repeat(40),
  });
  const all = fields(payload);
  assert.equal(all.find(([id]) => id === "54")?.[1].length, 13);
  assert.equal(all.find(([id]) => id === "62")?.[1].length, 4 + 25);
});
