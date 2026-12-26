/** Where the dots of a carousel of slides stand. */
export type CarouselIndicatorAlignment =
  | 'top-start'
  | 'top-center'
  | 'top-end'
  | 'bottom-start'
  | 'bottom-center'
  | 'bottom-end'

/** How long a slide stays before the next one when nobody touches it, in milliseconds. */
export const CAROUSEL_AUTO_PLAY_INTERVAL = 4000

/** What a screen reader hears for a page, counted from 1. */
export const carouselPageLabel = (page: number): string => `Page ${page}`

export interface CarouselSlidesConfig {
  /** Whether it moves on by itself, and from the last page to the first. */
  autoPlay?: boolean
  /** The time between two of those moves, in milliseconds. */
  autoPlayInterval?: number
  /** Called with the page, from 0, that a reader or the time moved it to. */
  onPageChange?: (page: number) => void
}

export interface CarouselSlidesAPI {
  /** Glides to a page, from 0, and says so. The nearest one there is, if it has fewer. */
  goTo: (page: number) => void
  /** Shows a page without saying so, at once or gliding there. */
  setPage: (page: number, options?: { instant?: boolean }) => void
  setOptions: (config: CarouselSlidesConfig) => void
  /** Stops listening to the track. */
  destroy: () => void
}

const prefersStillness = () => globalThis.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false

/**
 * Turns the pages of a carousel. They are the children of `track`, side by
 * side, each as wide as it; the browser itself scrolls and swipes them.
 *
 * It waits while a pointer is over the element around the track, or the focus
 * in it, and it does not move by itself for someone who asked for less motion.
 */
export function createCarouselSlides(track: HTMLElement, config: CarouselSlidesConfig = {}): CarouselSlidesAPI {
  const root = track.parentElement ?? track
  let options = config
  let page = 0
  /** Whether it is on its way to `page`, past others that nobody asked for. */
  let gliding = false
  let hovered = false
  let timer: ReturnType<typeof setInterval> | undefined

  const last = () => Math.max(0, track.children.length - 1)

  const arrive = (to: number) => {
    if (to === page) return
    page = to
    options.onPageChange?.(page)
  }
  /** Follows the reader, who swipes or scrolls. */
  const follow = () => {
    if (track.clientWidth === 0) return
    // Right-to-left text scrolls into the negative.
    const shown = Math.min(last(), Math.round(Math.abs(track.scrollLeft) / track.clientWidth))
    if (gliding && shown !== page) return
    gliding = false
    arrive(shown)
  }
  const letGo = () => {
    if (!gliding) return
    gliding = false
    follow()
  }
  const scroll = (instant: boolean) => {
    const left = page * track.clientWidth
    // No scrolling, no event that ends it.
    gliding = Math.abs(Math.abs(track.scrollLeft) - left) > 1
    if (!gliding) return
    track.scrollTo({
      left: getComputedStyle(track).direction === 'rtl' ? -left : left,
      behavior: instant || prefersStillness() ? 'instant' : 'smooth',
    })
  }

  const setPage: CarouselSlidesAPI['setPage'] = (to, { instant = false } = {}) => {
    page = Math.max(0, Math.min(to, last()))
    scroll(instant)
  }
  const goTo: CarouselSlidesAPI['goTo'] = (to) => {
    arrive(Math.max(0, Math.min(to, last())))
    scroll(false)
  }

  const turn = () => {
    const waits = hovered || root.contains(document.activeElement) || document.hidden || prefersStillness()
    if (!waits && last() > 0) goTo(page === last() ? 0 : page + 1)
  }
  const start = () => {
    clearInterval(timer)
    timer = options.autoPlay ? setInterval(turn, options.autoPlayInterval ?? CAROUSEL_AUTO_PLAY_INTERVAL) : undefined
  }

  // A finger has no place above the page: it would leave the pages waiting.
  const enter = (event: PointerEvent) => {
    hovered = event.pointerType !== 'touch'
  }
  const leave = () => {
    hovered = false
  }

  track.addEventListener('scroll', follow, { passive: true })
  track.addEventListener('scrollend', letGo)
  track.addEventListener('pointerdown', letGo)
  track.addEventListener('wheel', letGo, { passive: true })
  root.addEventListener('pointerenter', enter)
  root.addEventListener('pointerleave', leave)
  start()

  return {
    goTo,
    setPage,
    setOptions(next) {
      const restarts = next.autoPlay !== options.autoPlay || next.autoPlayInterval !== options.autoPlayInterval
      options = next
      if (restarts) start()
    },
    destroy() {
      clearInterval(timer)
      track.removeEventListener('scroll', follow)
      track.removeEventListener('scrollend', letGo)
      track.removeEventListener('pointerdown', letGo)
      track.removeEventListener('wheel', letGo)
      root.removeEventListener('pointerenter', enter)
      root.removeEventListener('pointerleave', leave)
    },
  }
}
