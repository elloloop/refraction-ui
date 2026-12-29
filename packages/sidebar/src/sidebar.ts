import { isWithinPath } from '@refraction-ui/shared'

/** One entry. Its icon is text, or whatever `Icon` a framework can draw. */
export interface SidebarItem<Icon = string> {
  label: string
  href: string
  icon?: Icon
  /** Roles required to see this item */
  roles?: string[]
  /** The items below this one. One level is drawn, behind a button that shows and hides it. */
  children?: SidebarItem<Icon>[]
}

export interface SidebarSection<Icon = string> {
  title?: string
  items: SidebarItem<Icon>[]
}

export interface SidebarProps<Icon = string> {
  sections?: SidebarSection<Icon>[]
  currentPath?: string
  collapsed?: boolean
  userRoles?: string[]
}

export interface SidebarAPI<Icon = string> {
  ariaProps: Record<string, string>
  isActive: (href: string) => boolean
  isVisible: (item: SidebarItem<Icon>) => boolean
  itemAriaProps: (href: string) => Record<string, string>
  /** The one of an item's children that the page is, or lies under: the closest, if there are more. */
  currentChild: (item: SidebarItem<Icon>) => SidebarItem<Icon> | undefined
  visibleSections: SidebarSection<Icon>[]
}

export function createSidebar<Icon = string>(props: SidebarProps<Icon> = {}): SidebarAPI<Icon> {
  const { sections = [], currentPath, userRoles = [] } = props

  function isActive(href: string): boolean {
    return currentPath !== undefined && isWithinPath(currentPath, href)
  }

  function isVisible(item: SidebarItem<Icon>): boolean {
    if (!item.roles || item.roles.length === 0) return true
    return item.roles.some((role) => userRoles.includes(role))
  }

  const visibleSections = sections
    .map((section) => ({
      ...section,
      items: section.items
        .filter(isVisible)
        .map((item) => (item.children ? { ...item, children: item.children.filter(isVisible) } : item)),
    }))
    .filter((section) => section.items.length > 0)

  return {
    ariaProps: { role: 'navigation', 'aria-label': 'Sidebar' },
    isActive,
    isVisible,
    itemAriaProps: (href: string): Record<string, string> =>
      isActive(href) ? { 'aria-current': 'page' } : {},
    currentChild: (item) =>
      item.children
        ?.filter((child) => isActive(child.href))
        .reduce<SidebarItem<Icon> | undefined>(
          (closest, child) => (closest && closest.href.length >= child.href.length ? closest : child),
          undefined,
        ),
    visibleSections,
  }
}
