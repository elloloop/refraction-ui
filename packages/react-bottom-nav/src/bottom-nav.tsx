import * as React from 'react'
import {
  createBottomNav,
  bottomNavCountVariants,
  bottomNavHiddenLabelClass,
  bottomNavIconClass,
  bottomNavLabelClass,
  bottomNavTabsClass,
  bottomNavTabVariants,
  bottomNavVariants,
  type BottomNavPosition,
  type NavTab,
} from '@refraction-ui/bottom-nav'
import { cn } from '@refraction-ui/shared'

/** A tab whose icons are text, as in the core, or any node. */
export interface BottomNavTab extends Omit<NavTab, 'icon' | 'activeIcon'> {
  icon?: React.ReactNode
  /** Drawn instead of `icon` while the tab is current. */
  activeIcon?: React.ReactNode
}

export interface BottomNavProps extends React.HTMLAttributes<HTMLElement> {
  /** Tab items */
  tabs?: BottomNavTab[]
  /** Current pathname for active state */
  currentPath?: string
  /**
   * `fixed` to the end of the screen, or `static`, in its place on the page: for a layout that
   * gives the bar a row of its own. In `AppShell.MobileNav` the shell places it. Default: `fixed`.
   */
  position?: BottomNavPosition
  /** Whether the names are drawn below the icons. A screen reader says them all the same. Default: true. */
  showLabels?: boolean
  /** Whether the bar is a header: fixed to the start of the screen, with its line below. Default: false. */
  isHeader?: boolean
  /**
   * Draws a tab as your router's link: give it all the props it is called with.
   * Default: an `<a>`.
   */
  renderLink?: (props: React.ComponentPropsWithoutRef<'a'> & { href: string }) => React.ReactElement
}

/**
 * BottomNav component — renders a bottom navigation bar with a link for each tab.
 *
 * Uses the headless @refraction-ui/bottom-nav core for state and ARIA attributes.
 * A fixed bar is drawn in narrow windows only; a static one in every window.
 */
export const BottomNav = React.forwardRef<HTMLElement, BottomNavProps>(
  function BottomNav({ tabs = [], currentPath, position = 'fixed', showLabels = true, isHeader = false, renderLink, className, ...props }, ref) {
    const api = createBottomNav({ currentPath })
    const classes = cn(bottomNavVariants({ position, isHeader: isHeader ? 'true' : 'false' }), className)

    return (
      <nav ref={ref} data-slot="bottom-nav" data-position={position} className={classes} {...api.ariaProps} {...props}>
        <div className={bottomNavTabsClass}>
          {tabs.map((tab, index) => {
            const active = api.isActive(tab.href)
            const countText = api.countText(tab)
            const count = countText !== null && (
              <span aria-hidden="true" className={bottomNavCountVariants({ icon: tab.icon ? 'true' : 'false' })}>
                {countText}
              </span>
            )
            const link = {
              href: tab.href,
              className: bottomNavTabVariants({ active: active ? 'true' : 'false' }),
              ...api.tabAttributes(tab),
              children: (
                <>
                  {tab.icon ? (
                    <span aria-hidden="true" className={bottomNavIconClass}>
                      {active && tab.activeIcon ? tab.activeIcon : tab.icon}
                      {count}
                    </span>
                  ) : (
                    count
                  )}
                  <span className={showLabels || !tab.icon ? bottomNavLabelClass : bottomNavHiddenLabelClass}>{tab.label}</span>
                </>
              ),
            }
            return <React.Fragment key={`${index} ${tab.href}`}>{renderLink ? renderLink(link) : <a {...link} />}</React.Fragment>
          })}
        </div>
      </nav>
    )
  },
)
