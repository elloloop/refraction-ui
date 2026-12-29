import * as React from 'react'
import {
  LINK_CARD_URL_ICON_PATH,
  createLinkCard,
  linkCardContentClass,
  linkCardDescriptionClass,
  linkCardIconClass,
  linkCardTextClass,
  linkCardTitleClass,
  linkCardUrlClass,
  linkCardUrlIconClass,
  linkCardUrlTextClass,
  linkCardVariants,
} from '@refraction-ui/link-card'
import { cn } from '@refraction-ui/shared'
import { Slot } from '@refraction-ui/react-slot'

export interface LinkCardProps extends React.AnchorHTMLAttributes<HTMLAnchorElement> {
  /** The main line of the card. With `children` of your own it is the tooltip
   * of the link instead, as on any element. */
  title?: string
  /** A line or two under the title. */
  description?: React.ReactNode
  /** Where the card leads, in words, on one line at the bottom. */
  url?: string
  /** Stands before the words. Decorative. */
  icon?: React.ReactNode
  /** Dims the card and takes its link away. Defaults to `false`. */
  disabled?: boolean
  /** Content of your own, in place of the title, the description, the address
   * and the icon. */
  children?: React.ReactNode
  /** Merge the link card's classes/props onto the single child element
   * instead of rendering an `<a>` (Radix-style `asChild`) — e.g. compose with
   * a router `<Link>`. Expects exactly one React element child. */
  asChild?: boolean
}

export const LinkCard = React.forwardRef<HTMLAnchorElement, LinkCardProps>(
  function LinkCard(
    { className, asChild = false, disabled = false, title, description, url, icon, href, children, ...props },
    ref,
  ) {
    const api = createLinkCard({ href, disabled })
    const shared = {
      className: cn(linkCardVariants({ disabled: disabled ? 'true' : 'false' }), className),
      ...api.ariaProps,
      ...api.dataAttributes,
      href: disabled ? undefined : href,
    }
    // The pointer reaches a disabled card, for its cursor, so its presses stop here:
    // neither the caller's handlers nor an address an `asChild` child brings may act.
    const held = disabled
      ? {
          onClickCapture: (event: React.MouseEvent) => {
            event.preventDefault()
            event.stopPropagation()
          },
        }
      : undefined

    if (asChild) {
      return (
        <Slot ref={ref as React.Ref<HTMLElement>} {...shared} title={title} {...props} {...held}>
          {children}
        </Slot>
      )
    }

    if (children != null) {
      return (
        <a ref={ref} {...shared} title={title} {...props} {...held}>
          {children}
        </a>
      )
    }

    return (
      <a ref={ref} {...shared} {...props} {...held}>
        <span className={linkCardContentClass}>
          {icon != null && (
            <span className={linkCardIconClass} aria-hidden="true">
              {icon}
            </span>
          )}
          <span className={linkCardTextClass}>
            {title && <span className={linkCardTitleClass}>{title}</span>}
            {description != null && <span className={linkCardDescriptionClass}>{description}</span>}
            {url && (
              <span className={linkCardUrlClass}>
                <svg
                  viewBox="0 0 24 24"
                  className={linkCardUrlIconClass}
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <path d={LINK_CARD_URL_ICON_PATH} />
                </svg>
                <span className={linkCardUrlTextClass}>{url}</span>
              </span>
            )}
          </span>
        </span>
      </a>
    )
  },
)
