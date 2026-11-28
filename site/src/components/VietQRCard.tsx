import { encode } from "uqr";
import { useId, useMemo, useState, useSyncExternalStore } from "react";
import vietQRUrl from "#assets/VietQR.png";
import { vietQR } from "#data/SiteData";
import {
  buildVietQRPayload,
  maxAmountDigits,
  maxNoteLength,
  normalizeNote,
  parseAmount,
  sanitizeAmountText,
} from "#data/VietQR";
import type { Locale } from "#i18n/Locale";
import type { Messages } from "#i18n/vi";

const chipAmounts = [20_000, 50_000, 100_000, 200_000] as const;

/** An amount field holds the digits and up to four thousands separators. */
const maxAmountTextLength = maxAmountDigits + 4;

const quietZoneModules = 4;
const pngModulePixels = 8;

function moneyFormat(locale: Locale) {
  return new Intl.NumberFormat(locale === "vi" ? "vi-VN" : "en-US");
}

type Matrix = boolean[][];

/** True once the page runs in the browser; the prerendered page keeps the static image. */
function useIsClient(): boolean {
  return useSyncExternalStore(
    () => () => {},
    () => true,
    () => false,
  );
}

/** The code as an inline SVG: one path of dark modules on a white quiet zone. */
function QrSvg({ matrix, label }: { matrix: Matrix; label: string }) {
  const size = matrix.length + 2;
  let path = "";
  matrix.forEach((row, y) =>
    row.forEach((dark, x) => {
      if (dark) path += `M${x + 1} ${y + 1}h1v1h-1z`;
    }),
  );
  return (
    <svg
      role="img"
      aria-label={label}
      viewBox={`0 0 ${size} ${size}`}
      shapeRendering="crispEdges"
      className="box-border size-44 flex-none rounded-xl border border-ink/14 bg-white p-2"
    >
      <path d={path} fill="#000" />
    </svg>
  );
}

/** Paints the code on a canvas with the four-module quiet zone scanners expect, as a PNG. */
function matrixToPng(matrix: Matrix): Promise<Blob> {
  const side = (matrix.length + 2 * quietZoneModules) * pngModulePixels;
  const canvas = document.createElement("canvas");
  canvas.width = side;
  canvas.height = side;
  const context = canvas.getContext("2d");
  if (!context) return Promise.reject(new Error("No 2D canvas context."));
  context.fillStyle = "#fff";
  context.fillRect(0, 0, side, side);
  context.fillStyle = "#000";
  matrix.forEach((row, y) =>
    row.forEach((dark, x) => {
      if (!dark) return;
      context.fillRect(
        (x + quietZoneModules) * pngModulePixels,
        (y + quietZoneModules) * pngModulePixels,
        pngModulePixels,
        pngModulePixels,
      );
    }),
  );
  return new Promise((resolve, reject) =>
    canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error("No PNG."))), "image/png"),
  );
}

async function downloadPng(matrix: Matrix) {
  const url = URL.createObjectURL(await matrixToPng(matrix));
  const link = document.createElement("a");
  link.href = url;
  link.download = "Dau-VietQR.png";
  link.click();
  URL.revokeObjectURL(url);
}

const labelClass = "text-sm font-bold text-ink";
const hintClass = "m-0 text-[13px] leading-normal text-slate";
const inputClass =
  "box-border block h-12 w-full rounded-xl border-[1.5px] border-ink/35 bg-white px-3.5 font-[inherit] text-base text-ink";
const downloadClass =
  "inline-flex min-h-11 cursor-pointer items-center justify-center rounded-full border-[1.5px] border-ink bg-transparent px-[22px] font-[inherit] text-[15px] font-bold text-ink no-underline";

/**
 * The VietQR card (D39): amount chips, a free amount field, the name for the thank-you, and a
 * code that holds them. The code is built from the typed values in the browser and nothing
 * leaves the page; the prerendered page and a browser without scripts show the plain code.
 */
export function VietQRCard({ locale, messages }: { locale: Locale; messages: Messages }) {
  const t = messages.contribute;
  const ids = { amount: useId(), amountHint: useId(), name: useId(), nameHint: useId() };
  const [amountText, setAmountText] = useState("");
  const [nameText, setNameText] = useState("");
  const isClient = useIsClient();
  const money = moneyFormat(locale);
  const amountVnd = parseAmount(amountText);
  const note = normalizeNote(nameText);
  const matrix = useMemo<Matrix | undefined>(() => {
    if (!isClient) return undefined;
    const payload = buildVietQRPayload(vietQR, { amountVnd, note });
    return encode(payload, { ecc: "M", border: 0 }).data;
  }, [isClient, amountVnd, note]);
  const labelledRows = [
    [t.vietQRRecipient, vietQR.recipient],
    [t.vietQRBank, vietQR.bank],
    [t.vietQRAmount, amountVnd === undefined ? t.vietQRAmountNone : `${money.format(amountVnd)} ₫`],
    [t.vietQRMemo, note === "" ? t.vietQRMemoNone : note],
  ] as const;

  return (
    <form
      aria-labelledby="vietqr-title"
      onSubmit={(event) => event.preventDefault()}
      className="flex min-w-0 flex-col gap-[18px] rounded-[22px] bg-paper p-[clamp(20px,3vw,28px)] text-ink"
    >
      <div className="flex flex-col gap-1.5">
        <h4 id="vietqr-title" className="m-0 text-xl leading-tight font-extrabold text-ink">
          {t.vietQRTitle}
        </h4>
        <p className="m-0 text-sm leading-normal text-slate">{t.vietQRIntro}</p>
      </div>
      <fieldset className="m-0 flex min-w-0 flex-col gap-2 border-0 p-0">
        <legend className={`${labelClass} pb-2`}>{t.amountLegend}</legend>
        <div className="grid grid-cols-[repeat(auto-fit,minmax(104px,1fr))] gap-2">
          {chipAmounts.map((chip) => {
            const pressed = amountVnd === chip;
            return (
              <button
                key={chip}
                type="button"
                aria-pressed={pressed}
                onClick={() => setAmountText(pressed ? "" : money.format(chip))}
                className={`min-h-12 cursor-pointer rounded-xl border-[1.5px] px-2 font-[inherit] text-base font-bold whitespace-nowrap ${pressed ? "border-ink bg-ink text-paper" : "border-ink/35 bg-white text-ink"}`}
              >
                {money.format(chip)} ₫
              </button>
            );
          })}
        </div>
      </fieldset>
      <div className="flex flex-col gap-1.5">
        <label htmlFor={ids.amount} className={labelClass}>
          {t.amountLabel}
        </label>
        <input
          id={ids.amount}
          type="text"
          inputMode="numeric"
          autoComplete="off"
          maxLength={maxAmountTextLength}
          placeholder={t.amountPlaceholder}
          aria-describedby={ids.amountHint}
          value={amountText}
          onChange={(event) => setAmountText(sanitizeAmountText(event.target.value))}
          className={inputClass}
        />
        <p id={ids.amountHint} className={hintClass}>
          {t.amountHint}
        </p>
      </div>
      <div className="flex flex-col gap-1.5">
        <label htmlFor={ids.name} className={labelClass}>
          {t.nameLabel}
        </label>
        <input
          id={ids.name}
          type="text"
          autoComplete="off"
          maxLength={maxNoteLength}
          placeholder={t.namePlaceholder}
          aria-describedby={ids.nameHint}
          value={nameText}
          onChange={(event) => setNameText(event.target.value)}
          className={inputClass}
        />
        <p id={ids.nameHint} className={hintClass}>
          {t.nameHint}
        </p>
      </div>
      <div className="flex flex-wrap items-center gap-5 border-t border-ink/14 pt-[18px]">
        <div className="flex flex-none flex-col items-center gap-3">
          {matrix ? (
            <QrSvg matrix={matrix} label={t.vietQRAlt} />
          ) : (
            <img
              src={vietQRUrl}
              alt={t.vietQRAlt}
              width={176}
              height={176}
              className="box-border size-44 flex-none rounded-xl border border-ink/14 bg-white p-2"
            />
          )}
          {matrix ? (
            <button
              type="button"
              onClick={() => void downloadPng(matrix)}
              className={downloadClass}
            >
              {t.vietQRDownload}
            </button>
          ) : (
            <a href={vietQRUrl} download="Dau-VietQR.png" className={downloadClass}>
              {t.vietQRDownload}
            </a>
          )}
        </div>
        <dl aria-live="polite" className="m-0 flex min-w-0 flex-[1_1_180px] flex-col gap-2.5">
          {labelledRows.map(([label, value]) => (
            <div key={label} className="flex flex-col gap-px">
              <dt className="text-xs text-graphite">{label}</dt>
              <dd className="m-0 text-[15px] font-semibold [overflow-wrap:anywhere] text-ink">
                {value}
              </dd>
            </div>
          ))}
        </dl>
      </div>
      <p className={hintClass}>{t.vietQRFoot}</p>
    </form>
  );
}
