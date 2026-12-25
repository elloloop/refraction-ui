const COLLAPSIBLE = '[data-rfr-collapsible]'
const INITIALIZED = 'data-rfr-collapsible-init'

/**
 * Makes every collapsible on the page open and close. Each one sends a
 * `toggle` event, whose `detail.open` says which of the two it did.
 */
export function initCollapsibles(): void {
  document.querySelectorAll<HTMLElement>(COLLAPSIBLE).forEach((root) => {
    if (root.hasAttribute(INITIALIZED)) return
    root.setAttribute(INITIALIZED, '')

    // Not those of another collapsible inside the content.
    const own = (selector: string) =>
      Array.from(root.querySelectorAll<HTMLElement>(selector)).filter((part) => part.closest(COLLAPSIBLE) === root)

    // Enter and Space click a button by themselves.
    root.addEventListener('click', (event) => {
      const trigger = (event.target as HTMLElement).closest<HTMLButtonElement>('[data-rfr-collapsible-trigger]')
      if (!trigger || trigger.disabled || trigger.closest(COLLAPSIBLE) !== root || event.defaultPrevented) return

      const open = root.getAttribute('data-state') !== 'open'
      const state = open ? 'open' : 'closed'
      root.setAttribute('data-state', state)
      for (const part of own('[data-rfr-collapsible-trigger]')) {
        part.setAttribute('aria-expanded', String(open))
        part.setAttribute('data-state', state)
      }
      for (const part of own('[data-rfr-collapsible-content]')) {
        part.setAttribute('data-state', state)
        part.setAttribute('data-moved', 'true')
        part.hidden = !open
      }
      root.dispatchEvent(new CustomEvent('toggle', { detail: { open } }))
    })
  })
}
