import * as React from 'react'
import {
  createSidebar,
  sidebarVariants,
  sidebarBodyClass,
  sidebarHeadingClass,
  sidebarListClass,
  sidebarItemRowClass,
  sidebarItemVariants,
  sidebarIconClass,
  sidebarLabelClass,
  sidebarParentItemClass,
  sidebarSublistClass,
  sidebarToggleIconClass,
  sidebarToggleVariants,
  sidebarTooltipTriggerVariants,
  getSidebarInitial,
  type SidebarAPI,
  type SidebarItem,
  type SidebarSection,
} from '@refraction-ui/sidebar'
import { cn } from '@refraction-ui/shared'
import { Tooltip, TooltipTrigger, TooltipContent } from '@refraction-ui/react-tooltip'

export interface SidebarProps extends React.HTMLAttributes<HTMLElement> {
  /** Sidebar sections with items. An icon is text or any node. */
  sections?: SidebarSection<React.ReactNode>[]
  /** Current pathname for active state */
  currentPath?: string
  /** Whether the sidebar is collapsed */
  collapsed?: boolean
  /** User roles for visibility filtering */
  userRoles?: string[]
  /**
   * Draws a link in place of `<a>`, such as the one of a router. It gets all
   * the props of the link, its content among them.
   */
  renderLink?: (props: React.ComponentPropsWithoutRef<'a'> & { href: string }) => React.ReactElement
}

/**
 * Shows the label beside an entry of a collapsed sidebar on hover and focus.
 * Expanded it stays as a wrapper without a box, so that collapsing never
 * remounts the link, which would drop the keyboard focus.
 */
function EntryTooltip({ label, enabled, children }: { label: string; enabled: boolean; children: React.ReactNode }) {
  const [open, setOpen] = React.useState(false)
  if (open && !enabled) setOpen(false)

  return (
    <Tooltip open={open && enabled} onOpenChange={setOpen} placement="right">
      <TooltipTrigger
        className={sidebarTooltipTriggerVariants({ collapsed: enabled ? 'true' : 'false' })}
        // The tooltip only repeats the link's name, which is not to be said twice.
        aria-describedby={undefined}
      >
        {children}
      </TooltipTrigger>
      <TooltipContent data-slot="tooltip">{label}</TooltipContent>
    </Tooltip>
  )
}

/** One entry, and the entries below it behind a button. */
function SidebarEntry({
  item,
  api,
  collapsed,
  renderLink,
}: {
  item: SidebarItem<React.ReactNode>
  api: SidebarAPI<React.ReactNode>
  collapsed: boolean
  renderLink: SidebarProps['renderLink']
}) {
  const sublistId = React.useId()
  const children = item.children ?? []
  const currentChild = api.currentChild(item)
  const within = api.isActive(item.href) || currentChild !== undefined

  // The children show while the page is among them, until the reader hides them.
  const [open, setOpen] = React.useState(within)
  const [wasWithin, setWasWithin] = React.useState(within)
  if (within !== wasWithin) {
    setWasWithin(within)
    if (within) setOpen(true)
  }

  const link = (entry: SidebarItem<React.ReactNode>, active: 'true' | 'false' | 'within', className?: string) => {
    const icon = entry.icon ?? (collapsed ? getSidebarInitial(entry.label) : undefined)
    const linkProps = {
      href: entry.href,
      className: cn(sidebarItemVariants({ active, collapsed: collapsed ? 'true' : 'false' }), className),
      // The label is not on screen: the link is named by it, and a tooltip shows it.
      ...(collapsed && { 'aria-label': entry.label }),
      ...(active === 'true' && { 'aria-current': 'page' as const }),
      children: (
        <>
          {icon && (
            <span aria-hidden="true" className={sidebarIconClass}>
              {icon}
            </span>
          )}
          {!collapsed && <span className={sidebarLabelClass}>{entry.label}</span>}
        </>
      ),
    }
    return (
      <EntryTooltip label={entry.label} enabled={collapsed}>
        {renderLink ? renderLink(linkProps) : <a {...linkProps} />}
      </EntryTooltip>
    )
  }

  // Icons only: the entry stands for its children too.
  if (collapsed || children.length === 0) return <li>{link(item, within ? 'true' : 'false')}</li>

  const active = currentChild ? 'within' : within ? 'true' : 'false'
  return (
    <li>
      <div className={sidebarItemRowClass}>
        {link(item, active, sidebarParentItemClass)}
        <button
          type="button"
          className={sidebarToggleVariants({ active: active === 'true' ? 'true' : 'false' })}
          aria-label={item.label}
          aria-expanded={open}
          aria-controls={sublistId}
          onClick={() => setOpen(!open)}
        >
          <svg
            aria-hidden="true"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            className={sidebarToggleIconClass}
          >
            <path d="m6 9 6 6 6-6" />
          </svg>
        </button>
      </div>
      <ul id={sublistId} hidden={!open} className={sidebarSublistClass}>
        {children.map((child, index) => (
          <li key={`${index} ${child.href}`}>{link(child, child === currentChild ? 'true' : 'false')}</li>
        ))}
      </ul>
    </li>
  )
}

/**
 * Sidebar component — renders a vertical navigation panel with sections and items.
 *
 * Uses the headless @refraction-ui/sidebar core for state, visibility, and ARIA attributes.
 * Hidden in a window narrower than 768px, unless it stands in the drawer of an AppShell, a Sheet or a Dialog.
 */
export const Sidebar = React.forwardRef<HTMLElement, SidebarProps>(
  function Sidebar(
    {
      sections = [],
      currentPath,
      collapsed = false,
      userRoles,
      renderLink,
      className,
      ...props
    },
    ref,
  ) {
    const api = createSidebar({ sections, currentPath, collapsed, userRoles })
    const classes = cn(
      sidebarVariants({ collapsed: collapsed ? 'true' : 'false' }),
      className,
    )

    return (
      <aside ref={ref} data-slot="sidebar" className={classes} {...api.ariaProps} {...props}>
        <div className={sidebarBodyClass}>
          {api.visibleSections.map((section, sIdx) => (
            <div key={section.title ?? sIdx}>
              {section.title && !collapsed && (
                <h3 className={sidebarHeadingClass}>{section.title}</h3>
              )}
              <ul className={sidebarListClass}>
                {section.items.map((item, index) => (
                  // Two entries may lead to one address.
                  <SidebarEntry key={`${index} ${item.href}`} item={item} api={api} collapsed={collapsed} renderLink={renderLink} />
                ))}
              </ul>
            </div>
          ))}
        </div>
      </aside>
    )
  },
)
