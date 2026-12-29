import {
  formatNavItemCount,
  getNavItemAccessibleName,
  type NavItemCountLabelFormatter,
} from '@refraction-ui/nav-item'
import { isWithinPath } from '@refraction-ui/shared'

export interface NavTab {
  label: string
  href: string
  icon?: string
  activeIcon?: string
  /** How many things wait there, in a badge on the icon. None at zero; above 99 it reads "99+". */
  count?: number
  /** How a screen reader says the count after the label. Default: "3 unread". */
  countLabel?: NavItemCountLabelFormatter
  /** @deprecated Use `countLabel`. */
  formatCountLabel?: NavItemCountLabelFormatter
}

/** Where a bar stands: over the end of the screen, or in its place on the page. */
export type BottomNavPosition = 'fixed' | 'static'

export interface BottomNavProps {
  tabs?: NavTab[]
  currentPath?: string
}

export interface BottomNavAPI {
  ariaProps: Record<string, string>
  isActive: (href: string) => boolean
  tabAriaProps: (href: string) => Record<string, string>
  /** What the badge of a tab reads, or null when it has none. */
  countText: (tab: Pick<NavTab, 'count'>) => string | null
  /** The attributes of a tab: its state, and its count as part of its name. */
  tabAttributes: (tab: Pick<NavTab, 'label' | 'href' | 'count' | 'countLabel' | 'formatCountLabel'>) => Record<string, string>
}

export function createBottomNav(props: BottomNavProps = {}): BottomNavAPI {
  const { currentPath } = props

  function isActive(href: string): boolean {
    return currentPath !== undefined && isWithinPath(currentPath, href)
  }

  const tabAriaProps = (href: string): Record<string, string> =>
    isActive(href) ? { 'aria-current': 'page' } : {}
  const countText = (tab: Pick<NavTab, 'count'>) => formatNavItemCount(tab.count)

  return {
    ariaProps: { role: 'navigation', 'aria-label': 'Main navigation' },
    isActive,
    tabAriaProps,
    countText,
    tabAttributes: (tab) => ({
      'data-state': isActive(tab.href) ? 'active' : 'inactive',
      // Without a count the words of the tab are its name.
      ...(countText(tab) !== null && { 'aria-label': getNavItemAccessibleName(tab) }),
      ...tabAriaProps(tab.href),
    }),
  }
}
