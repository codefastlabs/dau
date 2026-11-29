import type { Season } from "#data/season";
import type { Messages } from "#i18n/vi";

// The seasonal band on top of the support card (docs/canvas/src/Contribute*.dc.html). Decoration
// only: the card's words and form do not change with the season (D39). Plum yellow and vermilion
// appear here and nowhere else (docs/internal/Brand.md, Vàng mai).

const spark = "M0 -8Q1.2 -1.2 8 0Q1.2 1.2 0 8Q-1.2 1.2 -8 0Q-1.2 -1.2 0 -8Z";
const rays = [0, 1, 2, 3, 4];

function Spark({ x, y, scale, pale = false, opacity = 1 }: SparkProps) {
  return (
    <path
      transform={`translate(${x} ${y}) scale(${scale})`}
      d={spark}
      className={pale ? "fill-ink-pale" : "fill-cream"}
      opacity={opacity}
    />
  );
}

interface SparkProps {
  x: number;
  y: number;
  scale: number;
  pale?: boolean;
  opacity?: number;
}

function Dots({ dots }: { dots: readonly (readonly [number, number, number, number])[] }) {
  return dots.map(([x, y, radius, opacity]) => (
    <circle key={`${x}-${y}`} cx={x} cy={y} r={radius} className="fill-cream" opacity={opacity} />
  ));
}

function Snowflake({ x, y, radius }: { x: number; y: number; radius: number }) {
  return (
    <g
      transform={`translate(${x} ${y})`}
      className="stroke-cream"
      strokeWidth="1.4"
      strokeLinecap="round"
      fill="none"
      opacity="0.9"
    >
      {[0, 60, 120].map((angle) => (
        <path key={angle} transform={`rotate(${angle})`} d={`M0 -${radius}V${radius}`} />
      ))}
      {[0, 60, 120, 180, 240, 300].map((angle) => (
        <path
          key={angle}
          transform={`rotate(${angle})`}
          d={`M-2.4 -${radius - 3}L0 -${radius - 0.4}L2.4 -${radius - 3}`}
        />
      ))}
    </g>
  );
}

function Christmas() {
  return (
    <>
      <Snowflake x={326} y={30} radius={11} />
      <Spark x={268} y={44} scale={1.1} opacity={0.95} />
      <Spark x={212} y={22} scale={0.8} pale />
      <Spark x={362} y={60} scale={0.6} opacity={0.8} />
      <Spark x={152} y={50} scale={0.55} pale opacity={0.9} />
      <Spark x={96} y={20} scale={0.45} opacity={0.7} />
      <Dots
        dots={[
          [300, 12, 1.6, 0.6],
          [246, 18, 1.2, 0.5],
          [236, 56, 1.8, 0.7],
          [190, 40, 1.3, 0.5],
          [176, 14, 1.8, 0.6],
          [128, 30, 1.4, 0.5],
          [120, 62, 1.7, 0.6],
          [74, 44, 1.3, 0.45],
          [350, 8, 1.2, 0.5],
          [296, 62, 1.4, 0.6],
          [200, 64, 1.1, 0.4],
          [60, 14, 1.6, 0.5],
          [340, 52, 1.5, 0.55],
          [284, 34, 1.1, 0.4],
        ]}
      />
    </>
  );
}

/** Lines running out from a centre, long and short in turn, each ending in a dot. */
function Burst({
  x,
  y,
  inner,
  outer,
  count,
  firstPale,
}: {
  x: number;
  y: number;
  inner: number;
  outer: number;
  count: number;
  firstPale: boolean;
}) {
  return Array.from({ length: count }, (_, index) => {
    const angle = (2 * Math.PI * index) / count;
    const long = index % 2 === 0;
    const reach = long ? outer : outer * 0.68;
    const pale = long === firstPale;
    const at = (radius: number) =>
      `${(x + radius * Math.cos(angle)).toFixed(1)} ${(y + radius * Math.sin(angle)).toFixed(1)}`;
    return (
      <g key={index} className={pale ? "fill-ink-pale stroke-ink-pale" : "fill-cream stroke-cream"}>
        <path
          d={`M${at(inner)}L${at(reach)}`}
          strokeWidth="1.6"
          strokeLinecap="round"
          fill="none"
        />
        <circle
          cx={(x + (reach + 4) * Math.cos(angle)).toFixed(1)}
          cy={(y + (reach + 4) * Math.sin(angle)).toFixed(1)}
          r="1.1"
          stroke="none"
          opacity="0.85"
        />
      </g>
    );
  });
}

function NewYear() {
  return (
    <>
      <Burst x={300} y={34} inner={9} outer={26} count={12} firstPale={false} />
      <Burst x={204} y={42} inner={6} outer={17} count={10} firstPale />
      <Burst x={112} y={24} inner={5} outer={13} count={8} firstPale={false} />
      <Spark x={352} y={14} scale={0.7} pale />
      <Spark x={250} y={58} scale={0.55} opacity={0.9} />
      <Spark x={160} y={60} scale={0.5} pale opacity={0.9} />
      <Spark x={48} y={44} scale={0.6} opacity={0.8} />
      <Dots
        dots={[
          [344, 56, 1.4, 0.6],
          [262, 12, 1.2, 0.6],
          [188, 14, 1.4, 0.6],
          [84, 54, 1.3, 0.6],
          [24, 22, 1.3, 0.6],
        ]}
      />
    </>
  );
}

function Blossom({ x, y, scale }: { x: number; y: number; scale: number }) {
  return <use href="#season-mai" transform={`translate(${x} ${y}) scale(${scale})`} />;
}

const fallingPetals = [
  [118, 74, 20, 0.95],
  [176, 86, 120, 0.9],
  [330, 84, 60, 0.95],
  [398, 90, 160, 0.85],
  [72, 64, 80, 0.8],
  [238, 92, 30, 0.85],
  [500, 52, 100, 0.8],
  [30, 84, 140, 0.7],
] as const;

function Tet() {
  return (
    <>
      <defs>
        <g id="season-mai">
          <g className="fill-mai">
            {[0, 72, 144, 216, 288].map((angle) => (
              <ellipse
                key={angle}
                cx="0"
                cy="-5.4"
                rx="3.9"
                ry="5.2"
                transform={`rotate(${angle})`}
              />
            ))}
          </g>
          <circle r="2.5" className="fill-mai-dark" />
          {rays.map((ray) => (
            <path
              key={ray}
              d="M0 -2.5V-5"
              className="stroke-mai-dark"
              strokeWidth="0.9"
              strokeLinecap="round"
              transform={`rotate(${ray * 72 + 36})`}
            />
          ))}
        </g>
        <ellipse id="season-petal" rx="3.2" ry="4.6" className="fill-mai" />
      </defs>
      <g className="stroke-cream" strokeWidth="3" strokeLinecap="round" fill="none">
        <path d="M520 82C474 88 426 68 372 64S268 70 218 52S116 44 52 36" />
        <path d="M446 76C452 62 454 48 458 36" />
        <path d="M374 64C366 50 358 40 352 30" />
        <path d="M296 68C291 76 289 80 285 85" />
        <path d="M226 54C222 42 216 32 212 22" />
        <path d="M150 45C146 38 142 32 134 28" />
      </g>
      <g className="stroke-cream" strokeWidth="2" strokeLinecap="round" fill="none">
        <path d="M410 70C412 62 418 58 424 56" />
        <path d="M264 64C262 58 256 54 250 52" />
        <path d="M96 40C94 32 98 26 104 22" />
      </g>
      <Blossom x={459} y={32} scale={1.75} />
      <Blossom x={350} y={26} scale={1.6} />
      <Blossom x={284} y={86} scale={1.5} />
      <Blossom x={211} y={19} scale={1.7} />
      <Blossom x={128} y={26} scale={1.4} />
      <Blossom x={46} y={36} scale={1.65} />
      <circle cx="426" cy="55" r="3.4" className="fill-mai" />
      <circle cx="249" cy="51" r="3" className="fill-mai" />
      <circle cx="105" cy="21" r="2.6" className="fill-mai" />
      {fallingPetals.map(([x, y, angle, opacity]) => (
        <use
          key={`${x}-${y}`}
          href="#season-petal"
          transform={`translate(${x} ${y}) rotate(${angle})`}
          opacity={opacity}
        />
      ))}
      <path
        d="M490 0V8"
        className="stroke-cream"
        strokeWidth="1.4"
        strokeLinecap="round"
        opacity="0.85"
      />
      <g transform="translate(490 8) rotate(-5)">
        <rect x="-12" y="0" width="24" height="32" rx="3.5" className="fill-vermilion" />
        <path
          d="M-12 0L0 12L12 0"
          className="stroke-cream"
          strokeWidth="1.5"
          strokeLinejoin="round"
          fill="none"
        />
        <circle cx="0" cy="18" r="3.6" className="fill-mai" />
        <path d="M-4.5 26H4.5" className="stroke-cream" strokeWidth="1.3" strokeLinecap="round" />
      </g>
    </>
  );
}

const art = {
  christmas: { width: 456, height: 86, viewBox: "0 0 380 72", drawing: <Christmas /> },
  newYear: { width: 456, height: 86, viewBox: "0 0 380 72", drawing: <NewYear /> },
  tet: { width: 520, height: 100, viewBox: "0 0 520 100", drawing: <Tet /> },
} as const;

/** Greeting and drawing for one season; on a phone the drawing goes above the greeting. */
export function SeasonBand({ season, messages }: { season: Season; messages: Messages }) {
  const t = messages.contribute;
  const greeting = {
    christmas: t.seasonChristmas,
    newYear: t.seasonNewYear,
    tet: t.seasonTet,
  }[season];
  const { width, height, viewBox, drawing } = art[season];
  return (
    <div className="flex flex-wrap items-center justify-between gap-x-6 gap-y-3 overflow-hidden border-b border-cream/14 bg-cream/7 px-[clamp(24px,4vw,44px)] py-3.5">
      <p className="m-0 max-w-[520px] flex-[1_1_280px] text-lg leading-[1.45] font-bold text-cream">
        {greeting}
      </p>
      <svg
        aria-hidden="true"
        focusable="false"
        width={width}
        height={height}
        viewBox={viewBox}
        preserveAspectRatio="xMaxYMid meet"
        className="block flex-none max-[640px]:order-first max-[640px]:h-auto max-[640px]:w-full"
      >
        {drawing}
      </svg>
    </div>
  );
}
