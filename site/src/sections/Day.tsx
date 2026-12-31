import type { ReactNode } from "react";
import { PauseButton } from "#components/PauseButton";
import { Section, SectionHeading } from "#components/SectionHeading";
import { keyCaps, typingExample, typingFrames } from "#data/examples";
import type { FrameTiming } from "#models/Frames";
import { TypingDemo } from "#models/Frames";
import type { SectionProps } from "#sections/context";

const addMarks = typingExample("day-add-marks-ca");
const freeMarks = typingExample("day-free-marks-pho");
const foreignConfig = typingExample("day-foreign-config");

const timing: FrameTiming = { stepSeconds: 0.8, holdSeconds: 3 };

function ChipIcon({ children }: { children: ReactNode }) {
  return (
    <svg
      width="14"
      height="14"
      viewBox="0 0 16 16"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.8"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {children}
    </svg>
  );
}

const icons = {
  morning: (
    <ChipIcon>
      <circle cx="8" cy="9" r="3" />
      <path d="M8 2v1.5M2.5 9H1M15 9h-1.5M3.8 4.8l1 1M12.2 4.8l-1 1M1 13h14" />
    </ChipIcon>
  ),
  noon: (
    <ChipIcon>
      <circle cx="8" cy="8" r="3" />
      <path d="M8 1v1.5M8 13.5V15M1 8h1.5M13.5 8H15M3 3l1 1M12 12l1 1M13 3l-1 1M4 12l-1 1" />
    </ChipIcon>
  ),
  afternoon: (
    <ChipIcon>
      <path d="M5 4 1.5 8 5 12M11 4l3.5 4-3.5 4M9.5 2.5l-3 11" />
    </ChipIcon>
  ),
  evening: (
    <ChipIcon>
      <path d="M13.5 9.5A6 6 0 0 1 6.5 2.5a6 6 0 1 0 7 7z" />
    </ChipIcon>
  ),
};

function Card({
  time,
  icon,
  model,
  title,
  text,
  dark = false,
}: {
  time: string;
  icon: ReactNode;
  model: ReactNode;
  title: string;
  text: ReactNode;
  dark?: boolean;
}) {
  return (
    <article
      data-reveal
      className={`row-span-4 box-border grid min-w-0 grid-rows-subgrid gap-y-4 rounded-[28px] border border-ink/8 p-7 ${dark ? "bg-ink text-cream" : "bg-card"}`}
    >
      <div>
        <span
          className={`inline-flex h-[26px] items-center gap-1.5 rounded-full px-2.5 text-[13px] font-semibold whitespace-nowrap ${dark ? "bg-cream/12 text-cream" : "bg-ink/8 text-ink"}`}
        >
          {icon}
          {time}
        </span>
      </div>
      <div
        className={`box-border flex min-h-[150px] flex-col justify-center gap-3.5 rounded-[18px] p-5 ${dark ? "bg-cream/8" : "bg-linen"}`}
      >
        {model}
      </div>
      <h3
        className={`m-0 text-[clamp(20px,1.9vw,24px)] font-bold ${dark ? "text-cream" : "text-charcoal"}`}
      >
        {title}
      </h3>
      <p
        className={`m-0 text-[clamp(16px,1.33vw,17px)] leading-[1.55] ${dark ? "text-cream/82" : "text-slate"}`}
      >
        {text}
      </p>
    </article>
  );
}

function CursorIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor" aria-hidden="true">
      <path d="M3 1.5v12l3.2-3 2.2 4.8 2-.9-2.2-4.7H12.5z" />
    </svg>
  );
}

function CheckIcon() {
  return (
    <svg
      width="20"
      height="20"
      viewBox="0 0 20 20"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className="mt-px flex-none"
    >
      <path d="M4 10.5 8 14.5 16 5.5" />
    </svg>
  );
}

/** The mark added after the word the cursor sits behind: click, then the mark key (D20). */
function AddMarksModel({ t }: { t: SectionProps["messages"]["day"] }) {
  const word = typingFrames(addMarks);
  const click = (
    <span className="inline-flex items-center gap-1.5">
      <CursorIcon />
      {t.addMarksKey}
    </span>
  );
  const frames = [
    { text: `${t.addMarksContext}${word[0]}${t.addMarksAfter}`, afterCaret: null },
    { text: `${t.addMarksContext}${word[0]}`, afterCaret: t.addMarksAfter },
    { text: `${t.addMarksContext}${word[1]}`, afterCaret: t.addMarksAfter },
  ];
  return (
    <TypingDemo
      small
      keys={[click, ...keyCaps(addMarks)]}
      frames={frames}
      keyForFrame={[-1, 0, 1]}
      timing={timing}
    />
  );
}

/** One typed example after text already in the field, a key per frame. */
function Typed({
  context,
  example,
  code = false,
}: {
  context: string;
  example: ReturnType<typeof typingExample>;
  code?: boolean;
}) {
  return (
    <TypingDemo
      small
      code={code}
      keys={keyCaps(example)}
      frames={typingFrames(example).map((text) => context + text)}
      timing={timing}
    />
  );
}

const shortcut = typingExample("day-shortcut-pho");

/** What each further feature gives, as text the reader recognizes at a glance. */
const samples: Record<string, ReactNode> = {
  methods: "Telex · VNI",
  tone: "hoà · hòa",
  capitals: (
    <>
      <span className="text-vermilion">C</span>ảm ơn bạn.
    </>
  ),
  shortcuts: `${typingFrames(shortcut).at(-2)} → ${shortcut.expected.trim()}`,
  period: "Xong.",
  apps: <span className="border-b-2 border-current">Việt</span>,
};

/** The features that need a line each: what it gives, its name and when it applies. */
function MoreFeatures({ t }: { t: SectionProps["messages"]["day"] }) {
  return (
    <ul className="m-0 grid list-none grid-cols-1 gap-x-10 p-0 min-[620px]:grid-cols-2 min-[960px]:grid-cols-3">
      {t.more.map(({ id, title, text }) => (
        <li key={id} className="border-t border-ink/12 py-6">
          <span
            lang="vi"
            aria-hidden="true"
            className="block text-[26px] leading-[1.35] font-bold text-ink"
          >
            {samples[id]}
          </span>
          <h3 className="m-0 mt-2.5 text-[18px] leading-[1.4] font-bold text-charcoal">{title}</h3>
          <p className="m-0 mt-1 text-base leading-[1.55] text-pretty text-slate">{text}</p>
        </li>
      ))}
    </ul>
  );
}

/** A day with Dấu: four cards, each at a time of day, with the animated part of its model. */
export function Day({ messages }: SectionProps) {
  const t = messages.day;
  return (
    <Section id="day">
      <SectionHeading eyebrow={t.eyebrow} title={t.title} titleTail={t.titleTail} />
      <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,440px),1fr))] gap-5">
        <Card
          time={t.morning}
          icon={icons.morning}
          model={<AddMarksModel t={t} />}
          title={t.addMarksTitle}
          text={t.addMarksText}
        />
        <Card
          time={t.noon}
          icon={icons.noon}
          model={<Typed context={t.noonContext} example={freeMarks} />}
          title={t.placementTitle}
          text={
            <>
              {t.placementText}{" "}
              <a href="#typing-table" className="font-bold text-ink underline">
                {t.placementLink}
              </a>
            </>
          }
        />
        <Card
          time={t.afternoon}
          icon={icons.afternoon}
          model={<Typed context={t.afternoonContext} example={foreignConfig} code />}
          title={t.foreignTitle}
          text={t.foreignText}
        />
        <Card
          dark
          time={t.evening}
          icon={icons.evening}
          model={
            <ul className="m-0 flex list-none flex-col gap-3.5 p-0 text-base leading-[1.4]">
              {t.easyPoints.map((point) => (
                <li key={point} className="flex items-start gap-3">
                  <CheckIcon />
                  <span>{point}</span>
                </li>
              ))}
            </ul>
          }
          title={t.easyTitle}
          text={t.easyText}
        />
      </div>
      <div className="-mt-6 flex justify-end">
        <PauseButton messages={messages} />
      </div>
      <MoreFeatures t={t} />
    </Section>
  );
}
