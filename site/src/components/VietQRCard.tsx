import { encode } from "uqr";
import { useId, useMemo, useState } from "react";
import { iconShapes } from "#data/app-icon-mark";
import { inkColor, paperColor, qrScene, type QrScene } from "#data/qr-style";
import { vietQR } from "#data/site-data";
import {
  buildVietQRPayload,
  maxAmountDigits,
  maxNoteLength,
  normalizeNote,
  parseAmount,
  sanitizeAmountText,
} from "#data/viet-qr";
import type { Locale } from "#i18n/locale";
import type { Messages } from "#i18n/vi";

const chipAmounts = [20_000, 50_000, 100_000, 200_000] as const;

/** An amount field holds the digits and up to four thousands separators. */
const maxAmountTextLength = maxAmountDigits + 4;

const pngPixels = 1024;
const pngFileName = "dau-vietqr.png";

function moneyFormat(locale: Locale) {
  return new Intl.NumberFormat(locale === "vi" ? "vi-VN" : "en-US");
}

/** The code as an inline SVG, so the prerendered page shows it without scripts. */
function QrSvg({ scene, label }: { scene: QrScene; label: string }) {
  const { logo } = scene;
  return (
    <svg
      role="img"
      aria-label={label}
      viewBox={`0 0 ${scene.side} ${scene.side}`}
      className="box-border aspect-square w-[220px] flex-none rounded-xl border border-ink/14 bg-snow max-[640px]:w-full max-[640px]:max-w-[280px]"
    >
      <path
        d={scene.dotsPath}
        fill="none"
        stroke={inkColor}
        strokeWidth={scene.dotWidth}
        strokeLinecap="round"
      />
      <path d={scene.findersPath} fill={inkColor} fillRule="evenodd" />
      <g transform={`translate(${logo.x} ${logo.y}) scale(${logo.scale})`}>
        {iconShapes.map((shape) => (
          <path key={shape.fill + shape.d.slice(0, 12)} d={shape.d} fill={shape.fill} />
        ))}
      </g>
    </svg>
  );
}

/** Paints the scene on a square canvas as a PNG, 1024 px wide. */
function sceneToPng(scene: QrScene): Promise<Blob> {
  const canvas = document.createElement("canvas");
  canvas.width = pngPixels;
  canvas.height = pngPixels;
  const context = canvas.getContext("2d");
  if (!context) return Promise.reject(new Error("No 2D canvas context."));
  context.fillStyle = paperColor;
  context.fillRect(0, 0, pngPixels, pngPixels);
  context.scale(pngPixels / scene.side, pngPixels / scene.side);
  context.strokeStyle = inkColor;
  context.lineWidth = scene.dotWidth;
  context.lineCap = "round";
  context.stroke(new Path2D(scene.dotsPath));
  context.fillStyle = inkColor;
  context.fill(new Path2D(scene.findersPath), "evenodd");
  context.translate(scene.logo.x, scene.logo.y);
  context.scale(scene.logo.scale, scene.logo.scale);
  for (const shape of iconShapes) {
    context.fillStyle = shape.fill;
    context.fill(new Path2D(shape.d));
  }
  return new Promise((resolve, reject) =>
    canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error("No PNG."))), "image/png"),
  );
}

function downloadBlob(blob: Blob) {
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = pngFileName;
  link.click();
  URL.revokeObjectURL(url);
}

async function downloadPng(scene: QrScene) {
  downloadBlob(await sceneToPng(scene));
}

/**
 * Hands the PNG to the system share sheet where the browser offers one for files (a phone's
 * "save image" lives there), and downloads it otherwise or when sharing is refused.
 */
async function savePng(scene: QrScene) {
  const blob = await sceneToPng(scene);
  const file = new File([blob], pngFileName, { type: "image/png" });
  if (navigator.canShare?.({ files: [file] })) {
    try {
      await navigator.share({ files: [file] });
      return;
    } catch (error) {
      if (error instanceof DOMException && error.name === "AbortError") return;
    }
  }
  downloadBlob(blob);
}

const labelClass = "text-sm font-bold text-ink";
const hintClass = "m-0 text-[13px] leading-normal text-slate";
const inputClass =
  "box-border block h-12 w-full rounded-xl border-[1.5px] border-ink/35 bg-card px-3.5 font-[inherit] text-base text-ink";
const downloadClass =
  "inline-flex min-h-11 cursor-pointer items-center justify-center rounded-full border-[1.5px] border-ink bg-transparent px-[22px] font-[inherit] text-[15px] font-bold text-ink no-underline";

const saveClass =
  "inline-flex min-h-[52px] w-full cursor-pointer items-center justify-center rounded-full border-0 bg-action px-[22px] font-[inherit] text-base font-bold text-on-action";

/**
 * The VietQR card (D39): amount chips, a free amount field, the name for the thank-you, and a
 * code that holds them. The code is built from the typed values in the browser and nothing
 * leaves the page; the prerendered page already draws the plain code, so it shows without scripts.
 */
export function VietQRCard({ locale, messages }: { locale: Locale; messages: Messages }) {
  const t = messages.contribute;
  const ids = { amount: useId(), amountHint: useId(), name: useId(), nameHint: useId() };
  const [amountText, setAmountText] = useState("");
  const [nameText, setNameText] = useState("");
  const money = moneyFormat(locale);
  const amountVnd = parseAmount(amountText);
  const note = normalizeNote(nameText);
  const scene = useMemo(() => {
    const payload = buildVietQRPayload(vietQR, { amountVnd, note });
    return qrScene(encode(payload, { ecc: "H", border: 0 }).data);
  }, [amountVnd, note]);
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
                className={`min-h-12 cursor-pointer rounded-xl border-[1.5px] px-2 font-[inherit] text-base font-bold whitespace-nowrap ${pressed ? "border-action bg-action text-on-action" : "border-ink/35 bg-card text-ink"}`}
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
        <div className="flex flex-none flex-col items-center gap-3 max-[640px]:w-full">
          <QrSvg scene={scene} label={t.vietQRAlt} />
          <button
            type="button"
            onClick={() => void downloadPng(scene)}
            className={`${downloadClass} max-[640px]:hidden`}
          >
            {t.vietQRDownload}
          </button>
          <div className="hidden w-full flex-col gap-2.5 max-[640px]:flex">
            <button type="button" onClick={() => void savePng(scene)} className={saveClass}>
              {t.vietQRSave}
            </button>
            <p className={`${hintClass} text-center`}>{t.vietQRSaveHint}</p>
          </div>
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
