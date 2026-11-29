import type { ReactNode } from "react";
import { keyCaps, typingExample, typingFrames } from "#data/examples";
import type { Messages } from "#i18n/vi";
import { BuiltInReceives, InPlaceReceives, keySteps, SimulatedReceives } from "#models/AppReceives";
import { type FieldFrame, TypingDemo } from "#models/Frames";

const viet = typingExample("three-ways-viet");
const keys = keyCaps(viet);
const frames = typingFrames(viet);
const steps = keySteps(frames);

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
      className={`flex min-w-0 flex-col gap-4 rounded-3xl p-6 ${emphasized ? "border-2 border-ink bg-emphasis" : "border border-ink/8 bg-card"}`}
    >
      <h3
        className={`m-0 text-[15px] font-bold ${emphasized ? "text-ink dark:text-cream" : "text-ink"}`}
      >
        {title}
      </h3>
      {children}
      <p
        className={`m-0 text-[15px] leading-[1.55] ${emphasized ? "text-iron dark:text-ink-mist" : "text-iron"}`}
      >
        {caption}
      </p>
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
        />
        <BuiltInReceives {...receives} />
      </Card>
      <Card title={t.simulatedTitle} caption={t.simulatedCaption}>
        <TypingDemo keys={keys} frames={simulated.frames} keyForFrame={simulated.keyForFrame} />
        <SimulatedReceives {...receives} />
      </Card>
      <Card title={t.dauTitle} caption={t.dauCaption} emphasized>
        <TypingDemo keys={keys} frames={frames} />
        <InPlaceReceives {...receives} />
      </Card>
    </>
  );
}
