import { createCarousel } from '@refraction-ui/carousel'

const CAROUSEL = '[data-rfr-carousel]'
const INITIALIZED = 'data-rfr-carousel-init'
const ITEM = '[data-rfr-carousel-item]'
const PARTS = `${ITEM}, [data-rfr-carousel-trigger], [data-rfr-carousel-content]`

const valueOf = (part: Element) => decodeURIComponent(part.closest(ITEM)?.getAttribute('data-rfr-carousel-item') ?? '')

/**
 * Makes the panels of every carousel on the page open and close. Each one sends
 * a `change` event, whose `detail.value` is the open panel, or the list of open
 * panels when there may be several.
 */
export function initCarousels(): void {
  document.querySelectorAll<HTMLElement>(CAROUSEL).forEach((carousel) => {
    if (carousel.hasAttribute(INITIALIZED)) return
    carousel.setAttribute(INITIALIZED, '')

    const parts = () =>
      Array.from(carousel.querySelectorAll<HTMLElement>(PARTS)).filter((part) => part.closest(CAROUSEL) === carousel)

    const multiple = carousel.getAttribute('data-rfr-carousel') === 'multiple'
    const open = parts()
      .filter((part) => part.matches(`${ITEM}[data-state="open"]`))
      .map(valueOf)
    const api = createCarousel({
      type: multiple ? 'multiple' : 'single',
      collapsible: carousel.hasAttribute('data-rfr-carousel-collapsible'),
      defaultValue: multiple ? open : open[0],
    })

    api.subscribe(() => {
      for (const part of parts()) {
        const isOpen = api.isOpen(valueOf(part))
        part.setAttribute('data-state', isOpen ? 'open' : 'closed')
        if (part.hasAttribute('data-rfr-carousel-trigger')) part.setAttribute('aria-expanded', String(isOpen))
        if (part.hasAttribute('data-rfr-carousel-content')) part.hidden = !isOpen
      }
      carousel.dispatchEvent(new CustomEvent('change', { detail: { value: api.getState().value } }))
    })

    carousel.addEventListener('click', (event) => {
      if (event.defaultPrevented) return
      const trigger = (event.target as Element).closest('[data-rfr-carousel-trigger]')
      if (trigger?.closest(CAROUSEL) === carousel) api.toggleItem(valueOf(trigger))
    })
  })
}
