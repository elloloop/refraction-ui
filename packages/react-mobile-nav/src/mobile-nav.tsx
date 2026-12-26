import * as React from 'react'
import {
  createMobileNav,
  getNextMenuItemIndex,
  mobileNavVariants,
  mobileNavContentVariants,
  mobileNavTriggerVariants,
  mobileNavLinkVariants,
} from '@refraction-ui/mobile-nav'
import { cn, createKeyboardHandler, devWarn, getFocusableElements } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

interface MobileNavContextValue {
  open: boolean
  setOpen: (open: boolean) => void
  contentId: string
}

const MobileNavContext = React.createContext<MobileNavContextValue | null>(null)

function useMobileNavContext(): MobileNavContextValue {
  const ctx = React.useContext(MobileNavContext)
  if (!ctx) {
    devWarn(
      'react-mobile-nav/compound-outside-provider',
      'A MobileNav compound component was rendered outside of <MobileNav>. Wrap it in <MobileNav>.',
    )
    throw new Error('MobileNav compound components must be used within <MobileNav>')
  }
  return ctx
}

/* ------------------------------------------------------------------ */
/*  MobileNav (root)                                                   */
/* ------------------------------------------------------------------ */

export interface MobileNavProps extends React.HTMLAttributes<HTMLElement> {
  open?: boolean
  onOpenChange?: (open: boolean) => void
  defaultOpen?: boolean
}

/**
 * MobileNav — root wrapper that manages open/closed state via context.
 * Supports both controlled (open + onOpenChange) and uncontrolled (defaultOpen) usage.
 */
export const MobileNav = React.forwardRef<HTMLElement, MobileNavProps>(
  function MobileNav({ open: controlledOpen, onOpenChange, defaultOpen = false, className, children, ...props }, ref) {
    const [uncontrolledOpen, setUncontrolledOpen] = React.useState(defaultOpen)
    const isControlled = controlledOpen !== undefined
    const open = isControlled ? controlledOpen : uncontrolledOpen

    const setOpen = React.useCallback(
      (value: boolean) => {
        if (!isControlled) {
          setUncontrolledOpen(value)
        }
        onOpenChange?.(value)
      },
      [isControlled, onOpenChange],
    )

    const ownId = `rfr-mobile-nav-${React.useId()}`
    const api = createMobileNav({ open, onOpenChange: setOpen, id: props.id ?? ownId })

    const handleKeyDown = (event: React.KeyboardEvent<HTMLElement>) => {
      const nav = event.currentTarget
      const trigger = Array.from(nav.querySelectorAll<HTMLElement>('[aria-controls]')).find(
        (element) => element.getAttribute('aria-controls') === api.contentProps.id,
      )
      createKeyboardHandler(api.keyboardHandlers)(event.nativeEvent)
      if (!open) return

      if (event.key === 'Escape') {
        event.preventDefault()
        trigger?.focus()
        return
      }

      const items = (getFocusableElements(nav) as HTMLElement[]).filter(
        (element) => element.getAttribute('role') === 'menuitem',
      )
      const current = items.indexOf(event.target as HTMLElement)
      // A field in the menu keeps its own arrow keys.
      if (current < 0 && event.target !== trigger) return
      const next = getNextMenuItemIndex(current, event.key, items.length)
      if (next === null) return
      event.preventDefault()
      items[next].focus()
    }

    const contextValue = React.useMemo<MobileNavContextValue>(
      () => ({ open, setOpen, contentId: api.contentProps.id as string }),
      [open, setOpen, api.contentProps.id],
    )

    return (
      <MobileNavContext.Provider value={contextValue}>
        <nav
          ref={ref}
          className={cn(mobileNavVariants(), className)}
          aria-label="Main navigation"
          onKeyDown={handleKeyDown}
          {...props}
        >
          {children}
        </nav>
      </MobileNavContext.Provider>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  MobileNavTrigger                                                   */
/* ------------------------------------------------------------------ */

export interface MobileNavTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

/**
 * MobileNavTrigger — hamburger button that toggles the mobile nav.
 */
export const MobileNavTrigger = React.forwardRef<HTMLButtonElement, MobileNavTriggerProps>(
  function MobileNavTrigger({ className, children, ...props }, ref) {
    const { open, setOpen, contentId } = useMobileNavContext()

    return (
      <button
        ref={ref}
        type="button"
        aria-expanded={open}
        aria-controls={contentId}
        aria-label="Toggle menu"
        className={cn(mobileNavTriggerVariants(), className)}
        onClick={() => setOpen(!open)}
        {...props}
      >
        {children ?? (
          <svg
            width="24"
            height="24"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            {open ? (
              <>
                <line x1="18" y1="6" x2="6" y2="18" />
                <line x1="6" y1="6" x2="18" y2="18" />
              </>
            ) : (
              <>
                <line x1="4" y1="6" x2="20" y2="6" />
                <line x1="4" y1="12" x2="20" y2="12" />
                <line x1="4" y1="18" x2="20" y2="18" />
              </>
            )}
          </svg>
        )}
      </button>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  MobileNavContent                                                   */
/* ------------------------------------------------------------------ */

export interface MobileNavContentProps extends React.HTMLAttributes<HTMLDivElement> {}

/**
 * MobileNavContent — the collapsible dropdown panel that holds nav links.
 */
export const MobileNavContent = React.forwardRef<HTMLDivElement, MobileNavContentProps>(
  function MobileNavContent({ className, children, ...props }, ref) {
    const { open, contentId } = useMobileNavContext()
    const state = open ? 'open' : 'closed'

    return (
      <div
        ref={ref}
        id={contentId}
        role="menu"
        data-state={state}
        className={cn(mobileNavContentVariants({ state }), className)}
        {...props}
      >
        {children}
      </div>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  MobileNavLink                                                      */
/* ------------------------------------------------------------------ */

export interface MobileNavLinkProps extends React.AnchorHTMLAttributes<HTMLAnchorElement> {}

/**
 * MobileNavLink — a styled link inside the mobile nav dropdown. The one with
 * `aria-current` is drawn as the page the person is on. Choosing one closes the
 * menu: a router stays on the page.
 */
export const MobileNavLink = React.forwardRef<HTMLAnchorElement, MobileNavLinkProps>(
  function MobileNavLink({ className, children, onClick, ...props }, ref) {
    const nav = React.useContext(MobileNavContext)
    const current = props['aria-current']
    return (
      <a
        ref={ref}
        role="menuitem"
        onClick={(event) => {
          onClick?.(event)
          if (nav?.open) nav.setOpen(false)
        }}
        className={cn(
          mobileNavLinkVariants({ current: current && current !== 'false' ? 'true' : 'false' }),
          className,
        )}
        {...props}
      >
        {children}
      </a>
    )
  },
)
