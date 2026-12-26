import * as React from 'react'
import { cn, devWarn } from '@refraction-ui/shared'
import {
  carouselClass,
  carouselContentClass,
  carouselContentInnerClass,
  carouselHeadingClass,
  carouselIconClass,
  carouselItemClass,
  carouselTriggerClass,
  createCarousel,
  isItemOpen,
  type CarouselAPI,
  type CarouselState,
} from '@refraction-ui/carousel'

const CarouselContext = React.createContext<{
  state: CarouselState
  toggleItem: CarouselAPI['toggleItem']
} | null>(null)

export interface CarouselProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'defaultValue' | 'onChange'> {
  type?: 'single' | 'multiple'
  collapsible?: boolean
  defaultValue?: string | string[]
  value?: string | string[]
  onValueChange?: (value: string | string[]) => void
}

export const Carousel = React.forwardRef<HTMLDivElement, CarouselProps>(
  function Carousel({ className, type = 'single', collapsible, value: controlledValue, defaultValue, onValueChange, ...props }, ref) {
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

const CarouselItemContext = React.createContext<{
  value: string
  isOpen: boolean
  /** The id of the panel, which its title names as what it opens. */
  contentId: string
  setContentId: (id: string) => void
} | null>(null)

export interface CarouselItemProps extends React.HTMLAttributes<HTMLDivElement> {
  value: string
}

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

export interface CarouselTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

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

export interface CarouselContentProps extends React.HTMLAttributes<HTMLDivElement> {}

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
