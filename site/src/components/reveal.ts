const root = () => document.documentElement;

/**
 * Lets elements marked `data-reveal` rise and fade in once as they scroll into view (styles.css).
 * Elements already on screen or above it when the script runs stay as they are, so nothing in
 * the first screen moves on load. The root attribute that hides the rest is set last, and not
 * at all under reduced motion. Returns the cleanup.
 */
export function startReveal() {
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) return undefined;
  const pending: Element[] = [];
  for (const element of document.querySelectorAll("[data-reveal]:not([data-revealed])")) {
    if (element.getBoundingClientRect().top < innerHeight)
      element.setAttribute("data-revealed", "");
    else pending.push(element);
  }
  const observer = new IntersectionObserver(
    (entries) => {
      for (const entry of entries) {
        if (!entry.isIntersecting) continue;
        entry.target.setAttribute("data-revealed", "");
        observer.unobserve(entry.target);
      }
    },
    { rootMargin: "0px 0px -8% 0px" },
  );
  for (const element of pending) observer.observe(element);
  root().dataset.revealReady = "";
  return () => observer.disconnect();
}
