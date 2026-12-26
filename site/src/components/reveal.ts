const root = () => document.documentElement;

/** Blocks after the fourth in a row come in with it, so the last never waits long. */
const lastOrder = 3;

/** Runs `enter` once for each element, when `threshold` of it is inside the viewport less `margin`. */
function onceInView(
  elements: readonly Element[],
  options: IntersectionObserverInit,
  enter: (element: Element) => void,
) {
  const observer = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      observer.unobserve(entry.target);
      enter(entry.target);
    }
  }, options);
  for (const element of elements) observer.observe(element);
  return () => observer.disconnect();
}

/**
 * Lets elements marked `data-reveal` rise and fade in once as they scroll into view, side by side
 * ones one after another, and starts the drawings marked `data-play` once most of them is on
 * screen (styles.css). Elements already on screen or above it when the script runs stay as they
 * are, so nothing in the first screen moves on load. The root attribute that hides the rest is
 * set last, and not at all under reduced motion. Returns the cleanup.
 */
export function startReveal() {
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) return undefined;
  const pending: Element[] = [];
  for (const element of document.querySelectorAll<HTMLElement>(
    "[data-reveal]:not([data-revealed])",
  )) {
    const row = [...(element.parentElement?.children ?? [])].filter((sibling) =>
      sibling.hasAttribute("data-reveal"),
    );
    element.style.setProperty("--order", String(Math.min(row.indexOf(element), lastOrder)));
    if (element.getBoundingClientRect().top < innerHeight)
      element.setAttribute("data-revealed", "");
    else pending.push(element);
  }
  const stopReveal = onceInView(pending, { rootMargin: "0px 0px -12% 0px" }, (element) =>
    element.setAttribute("data-revealed", ""),
  );
  const stopPlay = onceInView(
    [...document.querySelectorAll("[data-play]:not([data-played])")],
    { threshold: 0.7 },
    (element) => element.setAttribute("data-played", ""),
  );
  root().dataset.revealReady = "";
  return () => {
    stopReveal();
    stopPlay();
  };
}
