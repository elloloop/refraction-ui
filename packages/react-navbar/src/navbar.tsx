import * as React from 'react'
import {
  createNavbar,
  navbarActionsClass,
  navbarInnerClass,
  navbarInnerCompactClass,
  navbarLinksClass,
  navbarLinksCompactVariants,
  navbarLinksOpenClass,
  navbarLogoClass,
  navbarLogoCompactClass,
  navbarMenuButtonClass,
  navbarMenuButtonCompactClass,
  navbarVariants,
  navLinkIconClass,
  navLinkLabelClass,
  navLinkVariants,
  type NavLink,
  type NavbarVariant,
} from '@refraction-ui/navbar'
import { cn } from '@refraction-ui/shared'

/** A link whose icon is text, as in the core, or any node. */
export interface NavbarLink extends Omit<NavLink, 'icon'> {
  icon?: React.ReactNode
}

export interface NavbarProps extends React.HTMLAttributes<HTMLElement> {
  /** Navigation links */
  links?: NavbarLink[]
  /** Current pathname for active state */
  currentPath?: string
  /** Visual variant */
  variant?: NavbarVariant
  /** Logo or brand slot */
  logo?: React.ReactNode
  /** Right-side actions slot */
  actions?: React.ReactNode
  /** Draws the bar as on a phone however wide the window is, for one inside a narrow part of a page */
  forceMobileLayout?: boolean
  /** Leaves out the menu that holds the links on a phone, for a page with a MobileNav of its own */
  hideMenu?: boolean
  /** Name of the button that opens that menu */
  menuLabel?: string
  /** Name of the navigation in the bar. 'Main navigation' by default */
  'aria-label'?: string
  /**
   * Draws a link in place of `<a>`, such as the one of a router. It gets all
   * the props of the link, its content among them.
   */
  renderLink?: (props: React.ComponentPropsWithoutRef<'a'> & { href: string }) => React.ReactElement
}

const WIDE_QUERY = '(min-width: 768px)'

function subscribeToWidth(changed: () => void) {
  const query = window.matchMedia?.(WIDE_QUERY)
  query?.addEventListener('change', changed)
  return () => query?.removeEventListener('change', changed)
}

/** Whether the window is wide; a server, which has none, draws for a wide one. */
function useWideWindow(): boolean {
  return React.useSyncExternalStore(
    subscribeToWidth,
    () => window.matchMedia?.(WIDE_QUERY).matches ?? true,
    () => true,
  )
}

/**
 * Navbar component — renders a sticky header with navigation links.
 *
 * Uses the headless @refraction-ui/navbar core for state and ARIA attributes.
 * In a window narrower than 768px, or with `forceMobileLayout`, the links stand in a menu, which a button opens.
 */
export const Navbar = React.forwardRef<HTMLElement, NavbarProps>(
  function Navbar(
    {
      links = [],
      currentPath,
      variant,
      logo,
      actions,
      forceMobileLayout = false,
      hideMenu = false,
      menuLabel = 'Menu',
      'aria-label': ariaLabel,
      renderLink,
      className,
      ...props
    },
    ref,
  ) {
    const api = createNavbar({ currentPath, variant })
    const classes = cn(navbarVariants({ variant }), className)
    const hasMenu = links.length > 0 && !hideMenu
    const [menuOpen, setMenuOpen] = React.useState(false)
    const linksId = React.useId()
    const menuButton = React.useRef<HTMLButtonElement>(null)
    const nav = React.useRef<HTMLElement>(null)

    // A wide window has the links in the bar. A phone draws the actions before
    // the button, and the Tab key has to take them in that order.
    const wide = useWideWindow()
    const phone = forceMobileLayout || !wide
    React.useEffect(() => {
      if (!phone) setMenuOpen(false)
    }, [phone])

    React.useEffect(() => {
      if (!menuOpen) return
      const onPointerDown = (event: PointerEvent) => {
        if (!nav.current?.contains(event.target as Node)) setMenuOpen(false)
      }
      document.addEventListener('pointerdown', onPointerDown)
      return () => document.removeEventListener('pointerdown', onPointerDown)
    }, [menuOpen])

    const button = hasMenu && (
      <button
        key="menu"
        ref={menuButton}
        type="button"
        className={forceMobileLayout ? navbarMenuButtonCompactClass : navbarMenuButtonClass}
        aria-label={menuLabel}
        aria-expanded={menuOpen}
        aria-controls={linksId}
        onClick={() => setMenuOpen(!menuOpen)}
      >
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
          {menuOpen ? (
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
      </button>
    )
    const list = (
      <ul
        key="links"
        id={hasMenu ? linksId : undefined}
        className={
          forceMobileLayout
            ? navbarLinksCompactVariants({ open: hasMenu && menuOpen ? 'true' : 'false' })
            : cn(navbarLinksClass, hasMenu && menuOpen && navbarLinksOpenClass)
        }
        // A router stays on the page, so a chosen link has to close the menu.
        onClick={(event) => {
          if ((event.target as Element).closest('a')) setMenuOpen(false)
        }}
      >
        {links.map((link, index) => {
          const linkProps = {
            href: link.href,
            className: navLinkVariants({ active: api.isActive(link.href) ? 'true' : 'false' }),
            ...api.linkAriaProps(link.href),
            children: (
              <>
                {link.icon && (
                  <span aria-hidden="true" className={navLinkIconClass}>
                    {link.icon}
                  </span>
                )}
                <span className={navLinkLabelClass} data-label={link.label}>
                  {link.label}
                </span>
              </>
            ),
          }
          return <li key={`${index} ${link.href}`}>{renderLink ? renderLink(linkProps) : <a {...linkProps} />}</li>
        })}
      </ul>
    )
    const actionsSlot = actions && (
      <div key="actions" className={navbarActionsClass}>
        {actions}
      </div>
    )

    return (
      <header ref={ref} className={classes} {...props}>
        <nav
          ref={nav}
          className={forceMobileLayout ? navbarInnerCompactClass : navbarInnerClass}
          {...api.ariaProps}
          {...(ariaLabel ? { 'aria-label': ariaLabel } : undefined)}
          onKeyDown={(event) => {
            if (event.key !== 'Escape' || !menuOpen) return
            event.preventDefault()
            setMenuOpen(false)
            menuButton.current?.focus()
          }}
        >
          {logo && <div className={forceMobileLayout ? navbarLogoCompactClass : navbarLogoClass}>{logo}</div>}
          {phone ? [actionsSlot, button, list] : [button, list, actionsSlot]}
        </nav>
      </header>
    )
  },
)
