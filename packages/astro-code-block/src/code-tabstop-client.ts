const watched = new WeakSet<Element>()

/** A tab stop only while there is something to scroll to, so that the arrow keys can do it. */
function read(element: Element): void {
  if (element.scrollWidth > element.clientWidth || element.scrollHeight > element.clientHeight) {
    element.setAttribute('tabindex', '0')
  } else {
    element.removeAttribute('tabindex')
  }
}

function watch(): void {
  for (const element of document.querySelectorAll('[data-rfr-code-tabstop]')) {
    read(element)
    if (watched.has(element)) continue
    watched.add(element)
    // A font that arrives late makes lines longer without resizing the element.
    document.fonts?.ready.then(() => read(element))
    if (typeof ResizeObserver !== 'undefined') new ResizeObserver(() => read(element)).observe(element)
  }
}

/**
 * Keeps each Astro `CodeBlockContent` of the page a tab stop only while it scrolls, on pages that
 * come later too. Until this runs, as on the server, it is one.
 */
export function initTabStops(): void {
  watch()
  // The same function again is no second listener.
  document.addEventListener('astro:page-load', watch)
}
