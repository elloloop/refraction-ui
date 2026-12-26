/** Tells the page that all of a text is there. */
export function finish(el: HTMLElement): void {
  el.dispatchEvent(new CustomEvent('rfr-animated-text-finish', { bubbles: true }))
}
