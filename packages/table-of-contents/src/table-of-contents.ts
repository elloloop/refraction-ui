export interface TocItem {
  id: string;
  text: string;
  level: number;
}

/** An entry an app gives itself. Without a `level` it counts as an `h2`. */
export type TocEntry = Omit<TocItem, 'level'> & { level?: number };

export function parseHeadings(container: HTMLElement, selectors = 'h2, h3, h4'): TocItem[] {
  const headings = Array.from(container.querySelectorAll(selectors));
  return headings.map(h => ({
    id: h.id || h.textContent?.toLowerCase().replace(/\s+/g, '-') || '',
    text: h.textContent || '',
    level: parseInt(h.tagName.charAt(1), 10)
  })).filter(h => h.id !== ''); // Ensure headings have IDs
}

/** The nearest element around a heading that scrolls on its own, or null where the window does. */
function scrollRootOf(heading: Element | undefined): Element | null {
  for (let el = heading?.parentElement; el && el !== document.body; el = el.parentElement) {
    if (el.scrollHeight > el.clientHeight && /auto|scroll/.test(getComputedStyle(el).overflowY)) return el
  }
  return null
}

/** Where in a box of this height a section counts as read: at the end of what `rootMargin` leaves of the box. */
function readingLine(height: number, rootMargin: string): number {
  const sides = rootMargin.trim().split(/\s+/)
  const bottom = sides[2] ?? sides[0]
  return height + (bottom.endsWith('%') ? (height * parseFloat(bottom)) / 100 : parseFloat(bottom))
}

/**
 * Tells which section is being read, at once and whenever that changes: the
 * last one whose heading is above a line a fifth down the window, or down the
 * box the headings scroll in. At the end of the scroll it is the last section,
 * whose heading may never get to that line. Nothing is told before the first
 * heading gets there.
 *
 * Of the options, `root` is another box to measure in, and the bottom of
 * `rootMargin` moves the line.
 */
export function observeHeadings(
  headingIds: string[],
  callback: (activeId: string) => void,
  { root, rootMargin = '0px 0px -80% 0px' }: IntersectionObserverInit = {}
): () => void {
  const headings = headingIds.flatMap(id => document.getElementById(id) ?? []);
  let current: string | undefined;
  let frame = 0;

  const update = () => {
    frame = 0;
    // Content that loads late may make a box scroll, so it is looked for each time.
    const box = root ? ('clientHeight' in root ? root : null) : scrollRootOf(headings[0]);
    const { clientHeight, scrollHeight, scrollTop } = box ?? document.documentElement;
    const line = (box ? box.getBoundingClientRect().top : 0) + readingLine(clientHeight, rootMargin);
    const atEnd = scrollTop > 0 && scrollTop + clientHeight >= scrollHeight - 1;
    const reading = atEnd
      ? headings.at(-1)
      : headings.filter(heading => heading.getBoundingClientRect().top <= line).at(-1) ??
        // Back above the first heading.
        (current === undefined ? undefined : headings[0]);
    if (!reading || reading.id === current) return;
    current = reading.id;
    callback(current);
  };
  const schedule = () => {
    frame ||= requestAnimationFrame(update);
  };

  const onScroll = ({ target }: Event) => {
    // A box beside the headings, such as a side bar, moves none of them.
    if (target && 'contains' in target && !headings.some(heading => (target as Node).contains(heading))) return;
    schedule();
  };

  update();
  // The scroll event of a box does not bubble, but it can be captured.
  const listener = { capture: true, passive: true };
  window.addEventListener('scroll', onScroll, listener);
  window.addEventListener('resize', schedule);

  return () => {
    cancelAnimationFrame(frame);
    window.removeEventListener('scroll', onScroll, listener);
    window.removeEventListener('resize', schedule);
  };
}
