/** Least room between a panel and the edges of what can be seen, unless it stood closer already. */
const GAP = 16

/**
 * Keeps a `position: fixed` panel inside what can be seen while an on-screen
 * keyboard covers part of the window, until what it returns is called. The
 * keyboard changes neither `100dvh` nor what `fixed` refers to, so the panel is
 * moved and made less high here; its content scrolls if the panel does. Without
 * a keyboard nothing is set on the panel.
 */
export function keepInVisibleArea(panel: HTMLElement): () => void {
  const root = panel.ownerDocument.documentElement
  const view = panel.ownerDocument.defaultView
  const area = view?.visualViewport
  if (!view || !area) return () => {}

  const { maxHeight, marginTop, marginBottom } = panel.style
  /** How the panel stands by itself, once the keyboard is there. */
  let own: { maxHeight: number; marginTop: number; marginBottom: number; gap: number } | undefined
  let shift = 0

  const letGo = () => {
    if (!own) return
    own = undefined
    shift = 0
    Object.assign(panel.style, { maxHeight, marginTop, marginBottom })
  }

  const fit = () => {
    // Zooming in shows less of the window too, but nothing covers it.
    if (area.height * area.scale > root.clientHeight - 1) return letGo()
    if (!own) {
      const style = view.getComputedStyle(panel)
      const box = panel.getBoundingClientRect()
      own = {
        // `none` is no number.
        maxHeight: Number.parseFloat(style.maxHeight) || Infinity,
        marginTop: Number.parseFloat(style.marginTop) || 0,
        marginBottom: Number.parseFloat(style.marginBottom) || 0,
        gap: Math.max(0, Math.min(GAP, box.top, root.clientHeight - box.bottom)),
      }
    }
    const top = area.offsetTop + own.gap
    const room = area.height - 2 * own.gap
    panel.style.maxHeight = `${Math.min(own.maxHeight, room)}px`
    const box = panel.getBoundingClientRect()
    const from = box.top - shift
    shift = Math.max(top - from, Math.min(0, top + room - box.height - from))
    // One of the two moves it: the first if it hangs from the top, the second if it stands on the bottom.
    panel.style.marginTop = `${own.marginTop + shift}px`
    panel.style.marginBottom = `${own.marginBottom - shift}px`
  }

  const fitAndReveal = () => {
    fit()
    const { activeElement } = panel.ownerDocument
    if (own && activeElement !== panel && panel.contains(activeElement)) activeElement!.scrollIntoView({ block: 'nearest' })
  }

  // A panel that slides in is only now where it stays.
  const arrived = (event: Event) => {
    if (event.target === panel) fit()
  }

  fit()
  area.addEventListener('resize', fitAndReveal)
  area.addEventListener('scroll', fit)
  panel.addEventListener('transitionend', arrived)
  return () => {
    area.removeEventListener('resize', fitAndReveal)
    area.removeEventListener('scroll', fit)
    panel.removeEventListener('transitionend', arrived)
    letGo()
  }
}
