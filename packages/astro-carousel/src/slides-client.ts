import { createCarouselSlides } from '@refraction-ui/carousel'

const SLIDES = '[data-rfr-carousel-slides]'
const INITIALIZED = 'data-rfr-carousel-init'

/**
 * Turns the pages of every carousel of slides on the page: with its buttons,
 * its dots, a swipe, or by themselves. Each one sends a `change` event, whose
 * `detail.page` is the page that is shown, from 0.
 */
export function initCarouselSlides(): void {
  document.querySelectorAll<HTMLElement>(SLIDES).forEach((carousel) => {
    if (carousel.hasAttribute(INITIALIZED)) return
    const own = <T extends HTMLElement>(selector: string) =>
      Array.from(carousel.querySelectorAll<T>(selector)).filter((part) => part.closest(SLIDES) === carousel)
    const [track] = own('[data-rfr-carousel-track]')
    if (!track) return
    carousel.setAttribute(INITIALIZED, '')

    const count = track.children.length
    const label = (index: number) =>
      (carousel.getAttribute('data-rfr-carousel-page-label') ?? '').replace('{page}', String(index + 1))
    const interval = carousel.getAttribute('data-rfr-carousel-auto-play')
    const arrows = own('[data-rfr-carousel-arrow]').map((button) => ({
      button,
      step: button.getAttribute('data-rfr-carousel-arrow') === 'next' ? 1 : -1,
    }))
    const [indicators] = own('[data-rfr-carousel-indicators]')
    const dots: HTMLElement[] = []
    let page = Math.max(0, Math.min(Number(carousel.getAttribute('data-rfr-carousel-slides')), count - 1))

    const api = createCarouselSlides(track, {
      autoPlay: interval !== null,
      autoPlayInterval: interval ? Number(interval) : undefined,
      onPageChange(next) {
        show(next)
        carousel.dispatchEvent(new CustomEvent('change', { detail: { page } }))
      },
    })

    const show = (next: number) => {
      page = next
      if (count > 0) track.setAttribute('aria-label', label(page))
      for (const { button, step } of arrows) {
        if (page + step < 0 || page + step >= count) button.setAttribute('aria-disabled', 'true')
        else button.removeAttribute('aria-disabled')
      }
      dots.forEach((dot, index) => {
        if (index === page) dot.setAttribute('aria-current', 'true')
        else dot.removeAttribute('aria-current')
      })
    }

    // One page leaves nothing to turn.
    if (count > 1) {
      for (const { button, step } of arrows) {
        button.hidden = false
        button.addEventListener('click', () => {
          if (!button.hasAttribute('aria-disabled')) api.goTo(page + step)
        })
      }
      const one = indicators?.querySelector('button')
      if (indicators && one) {
        for (let index = 0; index < count; index += 1) {
          const dot = one.cloneNode(true) as HTMLElement
          dot.setAttribute('aria-label', label(index))
          dot.addEventListener('click', () => api.goTo(index))
          dots.push(dot)
        }
        one.replaceWith(...dots)
        indicators.hidden = false
      }
    }
    show(page)
    api.setPage(page, { instant: true })
  })
}
