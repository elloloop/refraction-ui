/** How many open panels keep the page still, and what puts it back once the last one closes. */
let holders = 0
let restore = (): void => {}

/** Sets inline styles and returns what puts the ones before back. */
function setStyles(element: HTMLElement, styles: Record<string, string>): () => void {
  const before = Object.keys(styles).map((name) => [name, element.style.getPropertyValue(name)] as const)
  for (const [name, value] of Object.entries(styles)) element.style.setProperty(name, value)
  return () => {
    for (const [name, value] of before) element.style.setProperty(name, value)
  }
}

/**
 * Keeps the page behind a modal panel from scrolling until what it returns is
 * called. Panels over panels are counted: the page scrolls again once the last
 * one lets go. Where the scrollbar takes room the room stays, so nothing on the
 * page moves sideways.
 */
export function lockScroll(): () => void {
  if (typeof document === 'undefined') return () => {}
  if (holders++ === 0) {
    const root = document.documentElement
    const scrollbar = window.innerWidth - root.clientWidth
    // The window scrolls by the overflow of <html>, or by that of <body> while <html> has none.
    // On the other one it would make a new scroll container, and sticky parts would jump.
    const { overflow } = getComputedStyle(root)
    const scroller = overflow && overflow !== 'visible' ? root : document.body
    // The gutter also keeps the parts still that are fixed to the window.
    const room: Record<string, string> = globalThis.CSS?.supports?.('scrollbar-gutter', 'stable')
      ? { 'scrollbar-gutter': 'stable' }
      : { 'padding-right': `${scrollbar}px` }
    const undoRoom = setStyles(root, scrollbar > 0 ? room : {})
    const undoOverflow = setStyles(scroller, { overflow: 'hidden' })
    restore = () => {
      undoOverflow()
      undoRoom()
    }
  }

  let held = true
  return () => {
    if (!held) return
    held = false
    if (--holders === 0) restore()
  }
}
