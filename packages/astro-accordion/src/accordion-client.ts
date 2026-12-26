import { createAccordion } from '@refraction-ui/accordion'

const ACCORDION = '[data-rfr-accordion]'
const INITIALIZED = 'data-rfr-accordion-init'
const ITEM = '[data-rfr-accordion-item]'
const PARTS = `${ITEM}, [data-rfr-accordion-trigger], [data-rfr-accordion-content]`

const valueOf = (part: Element) =>
  decodeURIComponent(part.closest(ITEM)?.getAttribute('data-rfr-accordion-item') ?? '')

/**
 * Makes every accordion on the page open and close. Each one sends a `change`
 * event, whose `detail.value` is the open item, or the list of open items when
 * there may be several.
 */
export function initAccordions(): void {
  document.querySelectorAll<HTMLElement>(ACCORDION).forEach((accordion) => {
    if (accordion.hasAttribute(INITIALIZED)) return
    accordion.setAttribute(INITIALIZED, '')

    const parts = () =>
      Array.from(accordion.querySelectorAll<HTMLElement>(PARTS)).filter((part) => part.closest(ACCORDION) === accordion)

    const multiple = accordion.getAttribute('data-rfr-accordion') === 'multiple'
    const open = parts()
      .filter((part) => part.matches(`${ITEM}[data-state="open"]`))
      .map(valueOf)
    const api = createAccordion({
      type: multiple ? 'multiple' : 'single',
      collapsible: accordion.hasAttribute('data-rfr-accordion-collapsible'),
      defaultValue: multiple ? open : open[0],
    })

    api.subscribe(() => {
      for (const part of parts()) {
        const isOpen = api.isOpen(valueOf(part))
        const state = isOpen ? 'open' : 'closed'
        if (part.getAttribute('data-state') === state) continue
        part.setAttribute('data-state', state)
        if (part.hasAttribute('data-rfr-accordion-trigger')) part.setAttribute('aria-expanded', String(isOpen))
        if (part.hasAttribute('data-rfr-accordion-content')) {
          part.setAttribute('data-moved', 'true')
          part.hidden = !isOpen
        }
      }
      accordion.dispatchEvent(new CustomEvent('change', { detail: { value: api.getState().value } }))
    })

    accordion.addEventListener('click', (event) => {
      if (event.defaultPrevented) return
      const trigger = (event.target as Element).closest('[data-rfr-accordion-trigger]')
      if (trigger?.closest(ACCORDION) === accordion) api.toggleItem(valueOf(trigger))
    })
  })
}
