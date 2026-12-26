import * as React from 'react'
import { cn, devWarn } from '@refraction-ui/shared'
import {
  carouselArrowClass,
  carouselArrowIconPaths,
  carouselArrowSideClass,
  carouselClass,
  carouselContentClass,
  carouselContentInnerClass,
  carouselDotClass,
  carouselHeadingClass,
  carouselIconClass,
  carouselIndicatorClass,
  carouselIndicatorsAlignmentClass,
  carouselIndicatorsClass,
  carouselItemClass,
  carouselPageLabel,
  carouselSlideClass,
  carouselSlidesClass,
  carouselTrackClass,
  carouselTriggerClass,
  createCarousel,
  createCarouselSlides,
  isItemOpen,
  type CarouselAPI,
  type CarouselIndicatorAlignment,
  type CarouselSlidesAPI,
  type CarouselState,
} from '@refraction-ui/carousel'

const CarouselContext = React.createContext<{
  state: CarouselState
  toggleItem: CarouselAPI['toggleItem']
} | null>(null)

/**
 * The panels that a carousel is without a `type`.
 *
 * @deprecated Use `Accordion`, which is the same, or `type="slides"` for pages
 * that slide from side to side.
 */
export interface CarouselProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'defaultValue' | 'onChange'> {
  type?: 'single' | 'multiple'
  /**
   * With one panel at a time: whether the open one can be closed again (default true).
   *
   * @deprecated Use `Accordion`.
   */
  collapsible?: boolean
  /** @deprecated Use `Accordion`. */
  defaultValue?: string | string[]
  /** @deprecated Use `Accordion`. */
  value?: string | string[]
  /** @deprecated Use `Accordion`. */
  onValueChange?: (value: string | string[]) => void
}

/** Pages side by side, one at a time: swiped, turned with the buttons and the dots, or by themselves. */
export interface CarouselSlidesProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'defaultValue' | 'onChange'> {
  type: 'slides'
  /** The page that is shown, from 0. Change it to move there. A reader still moves on: `onPageChange` tells you. */
  page?: number
  /** The page that is shown first, from 0 (default 0). */
  defaultPage?: number
  /** Called with the page, from 0, that a reader or the time moved it to. */
  onPageChange?: (page: number) => void
  /** Whether there are buttons at the sides (default true). */
  showArrows?: boolean
  /** Whether there is a dot for each page (default true). */
  showIndicators?: boolean
  /** Where the dots stand (default 'bottom-center'). */
  indicatorAlignment?: CarouselIndicatorAlignment
  /**
   * Whether it moves on by itself. It waits while the pointer is over it or the
   * focus in it, and stays still for someone who asked for less motion.
   */
  autoPlay?: boolean
  /** The time between two of those moves, in milliseconds (default 4000). */
  autoPlayInterval?: number
  /** Name of the button to the page before (default 'Previous'). */
  previousLabel?: string
  /** Name of the button to the page after (default 'Next'). */
  nextLabel?: string
  /** What a screen reader calls a page, counted from 1 (default 'Page 1'). */
  pageLabel?: (page: number) => string
}

const CarouselSlides = React.forwardRef<HTMLDivElement, CarouselSlidesProps>(function CarouselSlides(
  {
    type: _type,
    page: ownPage,
    defaultPage = 0,
    onPageChange,
    showArrows = true,
    showIndicators = true,
    indicatorAlignment = 'bottom-center',
    autoPlay,
    autoPlayInterval,
    previousLabel = 'Previous',
    nextLabel = 'Next',
    pageLabel = carouselPageLabel,
    className,
    children,
    ...props
  },
  ref,
) {
  const pages = React.Children.toArray(children)
  const [moved, setMoved] = React.useState(ownPage ?? defaultPage)
  const last = Math.max(0, pages.length - 1)
  const page = Math.max(0, Math.min(moved, last))

  const track = React.useRef<HTMLDivElement>(null)
  const slides = React.useRef<CarouselSlidesAPI | null>(null)
  const first = React.useRef(page)
  React.useEffect(() => {
    const api = createCarouselSlides(track.current as HTMLDivElement)
    api.setPage(first.current, { instant: true })
    slides.current = api
    return api.destroy
  }, [])
  React.useEffect(() => {
    slides.current?.setOptions({
      autoPlay,
      autoPlayInterval,
      onPageChange: (next) => {
        setMoved(next)
        onPageChange?.(next)
      },
    })
  })
  React.useEffect(() => {
    if (ownPage === undefined) return
    setMoved(ownPage)
    slides.current?.setPage(ownPage)
  }, [ownPage])

  const arrow = (side: 'previous' | 'next', label: string, to: number) => {
    const ends = to < 0 || to > last
    return (
      <button
        type="button"
        aria-label={label}
        aria-disabled={ends || undefined}
        onClick={ends ? undefined : () => slides.current?.goTo(to)}
        className={cn(carouselArrowClass, carouselArrowSideClass[side])}
      >
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
          <path d={carouselArrowIconPaths[side]} />
        </svg>
      </button>
    )
  }

  return (
    <div ref={ref} role="group" aria-roledescription="carousel" className={cn(carouselSlidesClass, className)} {...props}>
      <div ref={track} tabIndex={0} role="group" aria-label={pages.length > 0 ? pageLabel(page + 1) : undefined} className={carouselTrackClass}>
        {pages.map((child, index) => (
          <div key={React.isValidElement(child) ? child.key : index} className={carouselSlideClass}>
            {child}
          </div>
        ))}
      </div>
      {showArrows && last > 0 && (
        <>
          {arrow('previous', previousLabel, page - 1)}
          {arrow('next', nextLabel, page + 1)}
        </>
      )}
      {showIndicators && last > 0 && (
        <div className={cn(carouselIndicatorsClass, carouselIndicatorsAlignmentClass[indicatorAlignment])}>
          <div>
            {pages.map((_, index) => (
              <button
                key={index}
                type="button"
                aria-label={pageLabel(index + 1)}
                aria-current={index === page || undefined}
                onClick={() => slides.current?.goTo(index)}
                className={carouselIndicatorClass}
              >
                <span className={carouselDotClass} />
              </button>
            ))}
          </div>
        </div>
      )}
    </div>
  )
})

const CarouselPanels = React.forwardRef<HTMLDivElement, CarouselProps>(
  function CarouselPanels({ className, type = 'single', collapsible, value: controlledValue, defaultValue, onValueChange, ...props }, ref) {
    // The headless core owns the open/closed state machine; it is created once
    // and props are synced into it below.
    const apiRef = React.useRef<CarouselAPI | null>(null)
    if (apiRef.current === null) {
      apiRef.current = createCarousel({ type, collapsible, defaultValue, value: controlledValue, onValueChange })
    }
    const api = apiRef.current

    const state = React.useSyncExternalStore(api.subscribe, api.getState, api.getState)

    React.useEffect(() => {
      api.setOptions({ type, collapsible, onValueChange })
    })
    React.useEffect(() => {
      if (controlledValue !== undefined) api.setValue(controlledValue)
    }, [api, controlledValue])

    return (
      <CarouselContext.Provider value={{ state, toggleItem: api.toggleItem }}>
        <div ref={ref} className={cn(carouselClass, className)} {...props} />
      </CarouselContext.Provider>
    )
  }
)

/** The options of `Other` that `Props` does not have, as ones that cannot be given. */
type Without<Props, Other> = { [Option in Exclude<keyof Other, keyof Props>]?: undefined }

/** With `type="slides"`, pages that slide from side to side. Without, panels that open and close, as in an `Accordion`. */
export const Carousel = React.forwardRef<
  HTMLDivElement,
  (CarouselProps & Without<CarouselProps, CarouselSlidesProps>) | (CarouselSlidesProps & Without<CarouselSlidesProps, CarouselProps>)
>(function Carousel(props, ref) {
  return props.type === 'slides' ? <CarouselSlides ref={ref} {...props} /> : <CarouselPanels ref={ref} {...props} />
})

const CarouselItemContext = React.createContext<{
  value: string
  isOpen: boolean
  /** The id of the panel, which its title names as what it opens. */
  contentId: string
  setContentId: (id: string) => void
} | null>(null)

/** @deprecated Use `AccordionItem`. */
export interface CarouselItemProps extends React.HTMLAttributes<HTMLDivElement> {
  value: string
}

/** @deprecated Use `AccordionItem`. */
export const CarouselItem = React.forwardRef<HTMLDivElement, CarouselItemProps>(
  function CarouselItem({ className, value, ...props }, ref) {
    const context = React.useContext(CarouselContext)
    if (!context) {
      devWarn(
        'react-carousel/carousel-item-outside-carousel',
        'CarouselItem was rendered outside of <Carousel>. Wrap it in <Carousel>.',
      )
      throw new Error('CarouselItem must be within Carousel')
    }

    const isOpen = isItemOpen(context.state, value)
    const [contentId, setContentId] = React.useState(React.useId())
    const item = React.useMemo(() => ({ value, isOpen, contentId, setContentId }), [value, isOpen, contentId])

    return (
      <CarouselItemContext.Provider value={item}>
        <div ref={ref} className={cn(carouselItemClass, className)} data-state={isOpen ? 'open' : 'closed'} {...props} />
      </CarouselItemContext.Provider>
    )
  }
)

/** @deprecated Use `AccordionTrigger`. */
export interface CarouselTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

/** @deprecated Use `AccordionTrigger`. */
export const CarouselTrigger = React.forwardRef<HTMLButtonElement, CarouselTriggerProps>(
  function CarouselTrigger({ className, children, onClick, ...props }, ref) {
    const carouselContext = React.useContext(CarouselContext)
    const itemContext = React.useContext(CarouselItemContext)

    if (!carouselContext || !itemContext) {
      devWarn(
        'react-carousel/carousel-trigger-outside-item',
        'CarouselTrigger was rendered outside of a <CarouselItem> within <Carousel>. Nest it inside <CarouselItem>.',
      )
      throw new Error('CarouselTrigger missing context')
    }

    return (
      <h3 className={carouselHeadingClass}>
        <button
          ref={ref}
          type="button"
          aria-expanded={itemContext.isOpen}
          aria-controls={itemContext.contentId}
          className={cn(carouselTriggerClass, className)}
          data-state={itemContext.isOpen ? 'open' : 'closed'}
          onClick={(event) => {
            onClick?.(event)
            if (!event.defaultPrevented) carouselContext.toggleItem(itemContext.value)
          }}
          {...props}
        >
          <span className="min-w-0 break-words">{children}</span>
          <svg
            xmlns="http://www.w3.org/2000/svg"
            width="24"
            height="24"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            className={carouselIconClass}
            aria-hidden="true"
          >
            <path d="m6 9 6 6 6-6"/>
          </svg>
        </button>
      </h3>
    )
  }
)

/** @deprecated Use `AccordionContent`. */
export interface CarouselContentProps extends React.HTMLAttributes<HTMLDivElement> {}

/** @deprecated Use `AccordionContent`. */
export const CarouselContent = React.forwardRef<HTMLDivElement, CarouselContentProps>(
  function CarouselContent({ className, children, id, ...props }, ref) {
    const itemContext = React.useContext(CarouselItemContext)
    const setContentId = itemContext?.setContentId
    React.useEffect(() => {
      if (id) setContentId?.(id)
    }, [id, setContentId])
    if (!itemContext) {
      devWarn(
        'react-carousel/carousel-content-outside-item',
        'CarouselContent was rendered outside of a <CarouselItem> within <Carousel>. Nest it inside <CarouselItem>.',
      )
      throw new Error('CarouselContent missing context')
    }

    return (
      <div
        ref={ref}
        id={id ?? itemContext.contentId}
        className={cn(carouselContentClass, className)}
        data-state={itemContext.isOpen ? 'open' : 'closed'}
        hidden={!itemContext.isOpen}
        {...props}
      >
        <div className={carouselContentInnerClass}>{children}</div>
      </div>
    )
  }
)
