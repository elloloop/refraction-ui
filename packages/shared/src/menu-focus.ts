/**
 * Gives the focus back to what opened a menu. A choice may have moved it
 * elsewhere, to a field it opened for example, and it then stays there: it only
 * goes back from the menu itself, or from nowhere.
 */
export function returnMenuFocus(target: HTMLElement | null | undefined, options?: FocusOptions): void {
  if (!target) return
  const active = target.ownerDocument.activeElement
  if (active && active !== target.ownerDocument.body && !active.closest('[role="menu"]')) return
  target.focus(options)
}
