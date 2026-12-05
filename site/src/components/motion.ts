import { useSyncExternalStore } from "react";

const listeners = new Set<() => void>();

const isPaused = () => document.documentElement.dataset.motion === "paused";

/** Pauses or resumes every looping animation of the page through one root attribute. */
export function togglePaused() {
  const root = document.documentElement;
  if (isPaused()) delete root.dataset.motion;
  else root.dataset.motion = "paused";
  for (const listener of listeners) listener();
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

/** Whether the animations are paused; the server and the first render are always playing. */
export function usePaused() {
  return useSyncExternalStore(subscribe, isPaused, () => false);
}
