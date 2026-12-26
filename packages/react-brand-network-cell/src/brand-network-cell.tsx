import * as React from 'react'
import {
  createBrandNetworkCell,
  brandNetworkCellVariants,
  brandNetworkCellGlyphClass,
  brandNetworkCellDomainRowClass,
  brandNetworkCellDomainClass,
  brandNetworkCellCurrentBadgeClass,
  brandNetworkCellBodyClass,
  brandNetworkCellLinkRowClass,
  brandNetworkCellLinkClass,
  brandNetworkCellLinkNameClass,
} from '@refraction-ui/brand-network-cell'
import { cn } from '@refraction-ui/shared'

export interface BrandNetworkCellProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'> {
  /** Single character or short string used as the brand monogram. */
  glyph: string
  /** CSS colour value for the glyph box background (brand tint). Applied via inline style. */
  glyphBg?: string
  /** CSS colour value for the glyph text (brand tint). Applied via inline style. */
  glyphColor?: string
  /** Primary identifier shown below the glyph (product domain or name). */
  domain: string
  /** Supporting description text. */
  body: string
  /** Where the product is. The whole cell leads there; without it the cell leads nowhere. */
  href?: string
  /** Text of the link at the bottom of the cell. Defaults to "Visit →". */
  linkLabel?: string
  /** Marks this cell as the current/active product in the network. */
  current?: boolean
}

/**
 * BrandNetworkCell — a card for surfacing related products in a brand network.
 *
 * Renders a glyph monogram (brand tint via inline style), the product domain,
 * a "You are here" badge when `current`, body copy, and an optional visit link.
 * The `current` variant outlines the card in the primary colour. A cell with an
 * `href` is one link: the pointer tints all of it, and the focus rings it.
 */
export const BrandNetworkCell = React.forwardRef<
  HTMLDivElement,
  BrandNetworkCellProps
>(
  function BrandNetworkCell(
    {
      glyph,
      glyphBg,
      glyphColor,
      domain,
      body,
      href,
      linkLabel,
      current = false,
      className,
      ...props
    },
    ref,
  ) {
    const api = createBrandNetworkCell({ current })

    return (
      <div
        ref={ref}
        aria-label={domain}
        className={cn(
          brandNetworkCellVariants({ current: current ? 'true' : 'false' }),
          className,
        )}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {/* Glyph box — brand tint via inline style, never Tailwind classes */}
        <div
          className={brandNetworkCellGlyphClass}
          style={{ background: glyphBg, color: glyphColor }}
          data-brand-colour={glyphBg != null || glyphColor != null ? '' : undefined}
          aria-hidden="true"
        >
          {glyph}
        </div>

        {/* Domain row */}
        <div className={brandNetworkCellDomainRowClass}>
          <span className={brandNetworkCellDomainClass}>{domain}</span>
          {current && (
            <span className={brandNetworkCellCurrentBadgeClass}>
              You are here
            </span>
          )}
        </div>

        {/* Body */}
        <p className={brandNetworkCellBodyClass}>{body}</p>

        {/* Optional link */}
        {href != null && (
          <div className={brandNetworkCellLinkRowClass}>
            <a href={href} className={brandNetworkCellLinkClass}>
              {linkLabel ?? 'Visit →'}
              <span className={brandNetworkCellLinkNameClass}>{` ${domain}`}</span>
            </a>
          </div>
        )}
      </div>
    )
  },
)
