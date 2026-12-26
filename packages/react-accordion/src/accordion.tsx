import * as React from 'react'
import { cn, devWarn, headingTag, type HeadingTag } from '@refraction-ui/shared'
import {
  createAccordion,
  isItemOpen,
  accordionVariants,
  accordionItemVariants,
  accordionTriggerVariants,
  accordionChevronClass,
  accordionContentVariants,
  accordionContentClipClass,
  accordionContentTextClass,
  type AccordionAPI,
  type AccordionState,
} from '@refraction-ui/accordion'

const AccordionContext = React.createContext<{
  state: AccordionState
  toggleItem: AccordionAPI['toggleItem']
  heading: HeadingTag
} | null>(null)

export interface AccordionProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'defaultValue' | 'onChange'> {
  /** One item open at a time (`single`, the default) or any number. */
  type?: 'single' | 'multiple'
  /** With one item at a time: whether the open one can be closed again. Defaults to `true`. */
  collapsible?: boolean
  /** The item, or items, open from the start. */
  defaultValue?: string | string[]
  /** The open item, or items, when your own state decides. */
  value?: string | string[]
  /** Called with the open item, or items, after each change. */
  onValueChange?: (value: string | string[]) => void
  /** The level of the headings that hold the triggers, from 1 to 6. Defaults to 3. */
  headingLevel?: number
}

export const Accordion = React.forwardRef<HTMLDivElement, AccordionProps>(
  function Accordion({ className, type = 'single', collapsible, value: controlledValue, defaultValue, onValueChange, headingLevel = 3, ...props }, ref) {
    // The headless core owns the open/closed state machine; it is created once
    // and props are synced into it below.
    const apiRef = React.useRef<AccordionAPI | null>(null)
    if (apiRef.current === null) {
      apiRef.current = createAccordion({ type, collapsible, defaultValue, value: controlledValue, onValueChange })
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
      <AccordionContext.Provider value={{ state, toggleItem: api.toggleItem, heading: headingTag(headingLevel) }}>
        <div ref={ref} className={cn(accordionVariants(), className)} {...props} />
      </AccordionContext.Provider>
    )
  }
)

const AccordionItemContext = React.createContext<{
  value: string
  isOpen: boolean
  /** Whether the item has opened or closed since it came on the page. */
  moved: boolean
  triggerId: string
  contentId: string
} | null>(null)

export interface AccordionItemProps extends React.HTMLAttributes<HTMLDivElement> {
  value: string
}

export const AccordionItem = React.forwardRef<HTMLDivElement, AccordionItemProps>(
  function AccordionItem({ className, value, ...props }, ref) {
    const context = React.useContext(AccordionContext)
    const id = React.useId()
    if (!context) {
      devWarn(
        'react-accordion/item-outside-accordion',
        '<AccordionItem> must be rendered inside an <Accordion>. The missing AccordionContext makes this throw.',
      )
      throw new Error('AccordionItem must be within Accordion')
    }

    const isOpen = isItemOpen(context.state, value)
    const [initiallyOpen] = React.useState(isOpen)
    const [moved, setMoved] = React.useState(false)
    if (!moved && isOpen !== initiallyOpen) setMoved(true)

    return (
      <AccordionItemContext.Provider value={{ value, isOpen, moved, triggerId: `${id}-trigger`, contentId: `${id}-content` }}>
        <div ref={ref} className={cn(accordionItemVariants(), className)} data-state={isOpen ? 'open' : 'closed'} {...props} />
      </AccordionItemContext.Provider>
    )
  }
)

export interface AccordionTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

export const AccordionTrigger = React.forwardRef<HTMLButtonElement, AccordionTriggerProps>(
  function AccordionTrigger({ className, children, onClick, ...props }, ref) {
    const accordionContext = React.useContext(AccordionContext)
    const itemContext = React.useContext(AccordionItemContext)

    if (!accordionContext || !itemContext) {
      devWarn(
        'react-accordion/trigger-missing-context',
        '<AccordionTrigger> must be rendered inside an <AccordionItem> within an <Accordion>. The missing AccordionContext/AccordionItemContext makes this throw.',
      )
      throw new Error('AccordionTrigger missing context')
    }

    const Heading = accordionContext.heading

    return (
      <Heading className="flex m-0 p-0">
        <button
          ref={ref}
          type="button"
          id={itemContext.triggerId}
          aria-expanded={itemContext.isOpen}
          aria-controls={itemContext.contentId}
          className={cn(accordionTriggerVariants(), className)}
          data-state={itemContext.isOpen ? 'open' : 'closed'}
          onClick={(event) => {
            onClick?.(event)
            if (!event.defaultPrevented) accordionContext.toggleItem(itemContext.value)
          }}
          {...props}
        >
          {children}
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
            aria-hidden="true"
            className={accordionChevronClass}
          >
            <path d="m6 9 6 6 6-6"/>
          </svg>
        </button>
      </Heading>
    )
  }
)

export interface AccordionContentProps extends React.HTMLAttributes<HTMLDivElement> {}

export const AccordionContent = React.forwardRef<HTMLDivElement, AccordionContentProps>(
  function AccordionContent({ className, children, ...props }, ref) {
    const itemContext = React.useContext(AccordionItemContext)
    if (!itemContext) {
      devWarn(
        'react-accordion/content-missing-context',
        '<AccordionContent> must be rendered inside an <AccordionItem>. The missing AccordionItemContext makes this throw.',
      )
      throw new Error('AccordionContent missing context')
    }

    return (
      <div
        ref={ref}
        id={itemContext.contentId}
        role="region"
        aria-labelledby={itemContext.triggerId}
        className={cn(accordionContentVariants(), className)}
        data-moved={itemContext.moved}
        data-state={itemContext.isOpen ? 'open' : 'closed'}
        hidden={!itemContext.isOpen}
        {...props}
      >
        <div className={accordionContentClipClass}>
          <div className={accordionContentTextClass}>{children}</div>
        </div>
      </div>
    )
  }
)
