import * as React from 'react'
import {
  adaptiveTabNavCountSlotVariants,
  adaptiveTabNavCountVariants,
  adaptiveTabNavIconClass,
  adaptiveTabNavItemVariants,
  adaptiveTabNavLabelClass,
  adaptiveTabNavVariants,
  createAdaptiveTabNav,
  type AdaptiveTabNavEntry,
} from '@refraction-ui/adaptive-tab-nav'
import { cn, devWarn } from '@refraction-ui/shared'

export interface AdaptiveTabNavItem<Id extends string = string> extends AdaptiveTabNavEntry<Id> {
  /** Drawn before the label (above it when docked); hidden from assistive tech, as the label names the tab. */
  icon?: React.ReactNode
}

export interface AdaptiveTabNavProps<Id extends string = string>
  extends Omit<React.HTMLAttributes<HTMLElement>, 'onSelect'> {
  /** The sections, in order. Ids must be unique. */
  items: readonly AdaptiveTabNavItem<Id>[]
  /** The section on screen, or `null` when the page belongs to none. */
  active: Id | null
  /**
   * Called with the chosen tab's id. The caller navigates, so a client-side
   * router can keep the page alive instead of reloading it.
   */
  onSelect: (id: Id) => void
}

/** The count of a tab, for the top bar or for the docked one. Its tab says it. */
function Count({ text, placement, icon }: { text: string | null; placement: 'inline' | 'corner'; icon: boolean }) {
  if (text === null) return null
  return (
    <span aria-hidden="true" className={adaptiveTabNavCountSlotVariants({ placement, icon: icon ? 'true' : 'false' })}>
      <span className={adaptiveTabNavCountVariants({ placement })}>{text}</span>
    </span>
  )
}

function AdaptiveTabNavInner<Id extends string>(
  { items, active, onSelect, className, ...props }: AdaptiveTabNavProps<Id>,
  ref: React.ForwardedRef<HTMLElement>,
) {
  const api = createAdaptiveTabNav(items, active)
  if (api.duplicateIds.length > 0) {
    devWarn(
      'react-adaptive-tab-nav/duplicate-id',
      'AdaptiveTabNav items share an id, so selecting one is ambiguous. Give every item its own id.',
      { ids: api.duplicateIds },
    )
  }
  return (
    <nav ref={ref} data-slot="adaptive-tab-nav" className={cn(adaptiveTabNavVariants(), className)} {...props}>
      {items.map((item, index) => {
        const hasIcon = item.icon != null && item.icon !== false
        const count = api.countText(index)
        return (
          <button
            key={item.id}
            type="button"
            className={adaptiveTabNavItemVariants({ active: index === api.activeIndex ? 'true' : 'false' })}
            {...api.itemAttributes(index)}
            onClick={() => onSelect(item.id)}
          >
            {hasIcon ? (
              <span aria-hidden="true" className={adaptiveTabNavIconClass}>
                {item.icon}
                <Count text={count} placement="corner" icon />
              </span>
            ) : null}
            <span className={adaptiveTabNavLabelClass} data-label={item.label}>
              {item.label}
            </span>
            <Count text={count} placement="inline" icon={hasIcon} />
          </button>
        )
      })}
    </nav>
  )
}

/**
 * AdaptiveTabNav — one primary navigation for a handful of top-level sections:
 * pill tabs inline in your top bar on a wide viewport, and a tab bar docked to
 * the bottom of the screen below 768px. Each tab is a native button, so Tab,
 * Enter and Space work as everywhere else; the active one is
 * `aria-current="page"`.
 */
export const AdaptiveTabNav = React.forwardRef(AdaptiveTabNavInner) as <Id extends string = string>(
  props: AdaptiveTabNavProps<Id> & { ref?: React.ForwardedRef<HTMLElement> },
) => React.ReactElement | null
