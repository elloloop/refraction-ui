import * as React from 'react'
import {
  createFooter,
  footerBottomVariants,
  footerColumnListClass,
  footerColumnTitleClass,
  footerColumnsClass,
  footerInnerClass,
  footerLinkClass,
  footerSocialClass,
  footerVariants,
  type FooterColumn,
  type SocialLink,
} from '@refraction-ui/footer'
import { cn } from '@refraction-ui/shared'

/** A social link whose icon may be drawn: text or an element. */
export interface FooterSocialLink extends Omit<SocialLink, 'icon'> {
  icon?: React.ReactNode
}

export interface FooterProps extends React.HTMLAttributes<HTMLElement> {
  /** Custom copyright text */
  copyright?: string
  /** Social media links */
  socialLinks?: FooterSocialLink[]
  /** Footer link columns */
  columns?: FooterColumn[]
  /** Year in the default copyright text. Default: the current one; pass it so that server and client agree around New Year. */
  year?: number
}

/**
 * Footer component — renders a site footer with copyright, social links, and link columns.
 *
 * Uses the headless @refraction-ui/footer core for state and ARIA attributes.
 */
export const Footer = React.forwardRef<HTMLElement, FooterProps>(
  function Footer(
    {
      copyright,
      socialLinks = [],
      columns = [],
      year,
      className,
      ...props
    },
    ref,
  ) {
    const api = createFooter({ copyright, columns, year })

    return (
      <footer ref={ref} className={cn(footerVariants(), className)} {...api.ariaProps} {...props}>
        <div className={footerInnerClass}>
          {columns.length > 0 && (
            <div className={footerColumnsClass}>
              {columns.map((column) => (
                <div key={column.title}>
                  <h3 className={footerColumnTitleClass}>{column.title}</h3>
                  <ul className={footerColumnListClass}>
                    {column.links.map((link) => (
                      <li key={`${link.label} ${link.href}`}>
                        <a href={link.href} className={footerLinkClass}>
                          {link.label}
                        </a>
                      </li>
                    ))}
                  </ul>
                </div>
              ))}
            </div>
          )}
          <div className={footerBottomVariants({ divided: columns.length > 0 ? 'true' : 'false' })}>
            <p>{api.copyrightText}</p>
            {socialLinks.length > 0 && (
              <div className={footerSocialClass}>
                {socialLinks.map((link) => (
                  <a
                    key={`${link.label} ${link.href}`}
                    href={link.href}
                    className={footerLinkClass}
                    aria-label={link.label}
                  >
                    {link.icon ?? link.label}
                  </a>
                ))}
              </div>
            )}
          </div>
        </div>
      </footer>
    )
  },
)
