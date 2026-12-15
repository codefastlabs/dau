import type { ReactNode } from "react";
import { keyCaps, typingExample, typingFrames } from "#data/examples";
import type { Messages } from "#i18n/vi";
import { BuiltInReceives, InPlaceReceives, keySteps, SimulatedReceives } from "#models/AppReceives";
import { type FieldFrame, modelTiming, TypingDemo } from "#models/Frames";

const viet = typingExample("three-ways-viet");
const keys = keyCaps(viet);
const frames = typingFrames(viet);
const steps = keySteps(frames);

/**
 * The three demos share one clock, so all three light the same key at the same time: a key that
 * replaces letters lasts two steps everywhere (the fake ⌫ and the retyped text), Space one more
 * step on the built-in card, and every card holds its result until the built-in one starts over.
 */
const slots = steps.map((step) => (step.kind === "replaced" ? 2 : 1));
const builtInSlots = [...slots, 1];
const cycleSeconds =
  modelTiming.stepSeconds * (1 + builtInSlots.reduce((sum, steps) => sum + steps, 0)) +
  modelTiming.holdSeconds;

/**
 * One card spans five rows of the section's grid (title, keys, field, strip, caption) and takes
 * them as a subgrid, so the same row lines up across the cards side by side.
 */
function Card({
  title,
  caption,
  emphasized = false,
  children,
}: {
  title: string;
  caption: string;
  emphasized?: boolean;
  children: ReactNode;
}) {
  return (
    <div
      data-reveal
      className={`row-span-5 grid min-w-0 grid-rows-subgrid gap-4 rounded-3xl p-6 ${emphasized ? "border-2 border-ink bg-emphasis" : "border border-ink/8 bg-card"}`}
    >
      <h3 className="m-0 text-[clamp(20px,1.9vw,24px)] font-bold text-ink">{title}</h3>
      {children}
      <p className="m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.55] text-iron">{caption}</p>
    </div>
  );
}

const underlined = (text: string) => (
  <span className="underline decoration-2 underline-offset-[5px]">{text}</span>
);

const fakeKey = (label: string) => <span className="key-cap ml-3 text-[13px]">{label}</span>;

/**
 * The simulated input method erases back to the text before the replaced letters and retypes
 * from there: a replacing key shows two frames, the fake ⌫ and the retyped text.
 */
function simulatedDemo(messages: Messages) {
  const t = messages.why;
  const demoFrames: FieldFrame[] = [frames[0] ?? ""];
  const keyForFrame = [-1];
  steps.forEach((step, key) => {
    const text = frames[key + 1] ?? "";
    if (step.kind === "replaced") {
      demoFrames.push({ text: step.kept, afterCaret: fakeKey(t.simulatedFakeDelete) });
      keyForFrame.push(key);
      demoFrames.push({ text, afterCaret: fakeKey(t.simulatedRetype) });
    } else {
      demoFrames.push(text);
    }
    keyForFrame.push(key);
  });
  return { frames: demoFrames, keyForFrame };
}

/** Three ways the same keys reach the app (N3, D13): underline, fake keys, in place. */
export function ThreeWays({ messages }: { messages: Messages }) {
  const t = messages.why;
  const receives = { messages, keys, steps, word: viet.expected };
  const simulated = simulatedDemo(messages);
  return (
    <>
      <Card title={t.builtInTitle} caption={t.builtInCaption}>
        <TypingDemo
          keys={[...keys, "Space"]}
          // Space commits the underlined word.
          frames={[...frames.map(underlined), `${viet.expected} `]}
          keySteps={builtInSlots}
          cycleSeconds={cycleSeconds}
        />
        <BuiltInReceives {...receives} />
      </Card>
      <Card title={t.simulatedTitle} caption={t.simulatedCaption}>
        <TypingDemo
          keys={keys}
          frames={simulated.frames}
          keyForFrame={simulated.keyForFrame}
          keySteps={slots}
          cycleSeconds={cycleSeconds}
        />
        <SimulatedReceives {...receives} />
      </Card>
      <Card title={t.dauTitle} caption={t.dauCaption} emphasized>
        <TypingDemo keys={keys} frames={frames} keySteps={slots} cycleSeconds={cycleSeconds} />
        <InPlaceReceives {...receives} />
      </Card>
    </>
  );
}
