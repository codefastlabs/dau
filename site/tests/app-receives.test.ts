import assert from "node:assert/strict";
import { test } from "vitest";
import { typingExample } from "#data/examples";
import { keySteps } from "#models/AppReceives";

test("each replacing key shows the text after the shared start, as Dấu sends it", () => {
  const steps = keySteps(typingExample("three-ways-viet").frames ?? []);
  assert.deepEqual(
    steps.map((step) => (step.kind === "typed" ? "typed" : `${step.before}→${step.after}`)),
    ["typed", "typed", "e→ê", "typed", "êt→ệt"],
  );
});
