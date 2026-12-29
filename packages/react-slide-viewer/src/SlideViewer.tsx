import * as React from 'react'
import {
  createSlideViewer,
  getSlideViewerKey,
  slideViewerVariants,
  progressBarVariants,
  slideTypeBadgeVariants,
  slideViewerBookmarkVariants,
  slideViewerContentClass,
  slideViewerCounterClass,
  slideViewerEmptyClass,
  slideViewerFooterClass,
  slideViewerHeaderClass,
  slideViewerNavButtonVariants,
  slideViewerProgressFillClass,
  slideViewerProseClass,
  type SlideData,
  type SlideViewerAPI,
  type BookmarkType,
  type SlideType,
} from '@refraction-ui/slide-viewer'
import { cn } from '@refraction-ui/shared'

export type { SlideData, BookmarkType, SlideType }

export interface SlideViewerProps {
  slides: SlideData[]
  initialSlide?: number
  onSlideChange?: (index: number) => void
  onComplete?: () => void
  className?: string
  size?: 'compact' | 'default' | 'full'
  /** Render function for custom slide content */
  renderSlide?: (slide: SlideData, index: number) => React.ReactNode
}

/** Whether a key pressed on the element moves its own caret or value. */
function takesArrowKeys(target: EventTarget | null): boolean {
  if (!(target instanceof HTMLElement)) return false
  return (
    target.isContentEditable ||
    ['INPUT', 'TEXTAREA', 'SELECT', 'AUDIO', 'VIDEO'].includes(target.tagName)
  )
}

/** How far a finger has to move across a slide to turn the page, in px. */
const SWIPE_DISTANCE = 50

/**
 * SlideViewer component — slide-based content viewer with navigation,
 * progress bar, type badges, and bookmark support.
 *
 * Uses the headless @refraction-ui/slide-viewer core for state and navigation.
 */
export const SlideViewer = React.forwardRef<HTMLDivElement, SlideViewerProps>(
  function SlideViewer(
    {
      slides,
      initialSlide,
      onSlideChange,
      onComplete,
      className,
      size,
      renderSlide,
    },
    ref,
  ) {
    const [, setTick] = React.useState(0)
    const rerender = () => setTick((t) => t + 1)

    const callbacks = React.useRef({ onSlideChange, onComplete })
    callbacks.current = { onSlideChange, onComplete }

    // The core reads the deck once. Another deck, such as one that has loaded,
    // gets a new core that goes on at the same slide with the same bookmarks.
    const deckRef = React.useRef<{ slides: SlideData[]; api: SlideViewerAPI } | null>(null)
    if (deckRef.current?.slides !== slides) {
      const before = deckRef.current?.api
      const api = createSlideViewer({
        slides,
        initialSlide: before?.state.totalSlides ? before.state.currentSlide : initialSlide,
        onSlideChange: (index) => callbacks.current.onSlideChange?.(index),
        onComplete: () => callbacks.current.onComplete?.(),
      })
      before?.state.bookmarks.forEach((type, slide) => api.state.bookmarks.set(slide, type))
      deckRef.current = { slides, api }
    }
    const api = deckRef.current.api

    const index = api.state.currentSlide
    const currentSlide: SlideData | undefined = slides[index]
    // React writes the slide again for a new object, which would start its video over.
    const slideContent = currentSlide?.content ?? ''
    const slideHtml = React.useMemo(() => ({ __html: slideContent }), [slideContent])
    const isLast = index === api.state.totalSlides - 1
    const isBookmarked = api.state.bookmarks.has(index)

    // The next slide starts at its top, wherever the one before was scrolled to.
    const contentRef = React.useRef<HTMLDivElement>(null)
    React.useEffect(() => {
      if (contentRef.current) contentRef.current.scrollTop = 0
    }, [index])

    // The core's keyboard handlers mutate state in place; re-render after a
    // handled key so the counter, progress bar, and buttons stay in sync.
    function handleKeyDown(event: React.KeyboardEvent<HTMLDivElement>) {
      if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return
      if (takesArrowKeys(event.target)) return
      const rtl = getComputedStyle(event.currentTarget).direction === 'rtl'
      const key = getSlideViewerKey(event.key, rtl)
      const handler = api.keyboardHandlers[key as keyof typeof api.keyboardHandlers]
      if (!handler) return
      handler(event as unknown as KeyboardEvent)
      rerender()
    }

    // A deck that is told to start elsewhere goes there.
    const startRef = React.useRef(initialSlide)
    React.useEffect(() => {
      if (startRef.current === initialSlide) return
      startRef.current = initialSlide
      deckRef.current?.api.goTo(initialSlide ?? 0)
      rerender()
    }, [initialSlide])

    // A finger that moves across the slide turns the page, in the reading direction.
    const swipe = React.useRef<{ x: number; y: number } | null>(null)
    function handlePointerDown(event: React.PointerEvent) {
      swipe.current = event.pointerType === 'touch' ? { x: event.clientX, y: event.clientY } : null
    }
    function handlePointerUp(event: React.PointerEvent) {
      const from = swipe.current
      swipe.current = null
      if (!from) return
      const across = event.clientX - from.x
      if (Math.abs(across) < SWIPE_DISTANCE || Math.abs(across) <= Math.abs(event.clientY - from.y)) return
      const rtl = getComputedStyle(event.currentTarget).direction === 'rtl'
      if (across < 0 === rtl) api.prev()
      else if (!isLast) api.next()
      rerender()
    }

    function handlePrev() {
      api.prev()
      // On the first slide the button turns off and would drop the focus, and
      // with it the arrow keys: the viewer takes it.
      if (api.state.currentSlide === 0) {
        contentRef.current?.parentElement?.focus({ preventScroll: true })
      }
      rerender()
    }

    function handleNext() {
      api.next()
      rerender()
    }

    function handleBookmark(type: BookmarkType) {
      api.toggleBookmark(type)
      rerender()
    }

    return (
      <div
        ref={ref}
        className={cn(slideViewerVariants({ size }), className)}
        onKeyDown={handleKeyDown}
        tabIndex={0}
      >
        {/* The counter below says the same in words. */}
        <div className={progressBarVariants({ position: 'top' })} aria-hidden="true">
          <div
            className={slideViewerProgressFillClass}
            style={{ width: `${api.progress * 100}%` }}
          />
        </div>

        <div className={slideViewerHeaderClass}>
          <div className="flex items-center gap-2">
            {currentSlide && (
              <span className={slideTypeBadgeVariants({ type: currentSlide.type })}>
                {currentSlide.type}
              </span>
            )}
            <span className={slideViewerCounterClass}>
              {currentSlide ? index + 1 : 0} / {api.state.totalSlides}
            </span>
          </div>
          <button
            type="button"
            onClick={() => handleBookmark('important')}
            disabled={!currentSlide}
            className={slideViewerBookmarkVariants({ bookmarked: isBookmarked ? 'true' : 'false' })}
            aria-pressed={isBookmarked}
            aria-label="Toggle bookmark"
          >
            <svg
              viewBox="0 0 24 24"
              stroke="currentColor"
              strokeWidth={2}
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <path d="M18 21l-6-4-6 4V5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2z" />
            </svg>
            {isBookmarked ? 'Bookmarked' : 'Bookmark'}
          </button>
        </div>

        <div
          ref={contentRef}
          className={slideViewerContentClass}
          onPointerDown={handlePointerDown}
          onPointerUp={handlePointerUp}
          onPointerCancel={() => (swipe.current = null)}
          {...api.getSlideAriaProps()}
        >
          {!currentSlide ? (
            <p className={slideViewerEmptyClass}>No slides</p>
          ) : renderSlide ? (
            renderSlide(currentSlide, index)
          ) : (
            <div
              className={slideViewerProseClass}
              dangerouslySetInnerHTML={slideHtml}
            />
          )}
        </div>

        <div className={slideViewerFooterClass}>
          <button
            type="button"
            onClick={handlePrev}
            disabled={index === 0}
            className={slideViewerNavButtonVariants({ variant: 'outline' })}
            aria-label="Previous slide"
          >
            Previous
          </button>
          <button
            type="button"
            onClick={handleNext}
            disabled={!currentSlide}
            className={slideViewerNavButtonVariants({ variant: 'primary' })}
            aria-label={isLast ? 'Complete' : 'Next slide'}
          >
            {isLast ? 'Complete' : 'Next'}
          </button>
        </div>
      </div>
    )
  },
)
