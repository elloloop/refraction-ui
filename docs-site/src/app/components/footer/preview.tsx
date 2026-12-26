import type * as React from 'react'
import { Footer } from '@refraction-ui/react-footer'
import { Scenery } from '../scenery'
import { columns, socialLinks } from './examples'

const look = {
  '--rfr-footer-font-size': '0.8125rem',
  '--rfr-footer-gap': '0.875rem',
  '--rfr-footer-padding-x': '1.25rem',
  '--rfr-footer-padding-y': '0.875rem',
  '--rfr-footer-column-width': '9rem',
} as React.CSSProperties

const short = columns.slice(0, 3).map((column) => ({ ...column, links: column.links.slice(0, 2) }))

/** What the components page shows for Footer: the end of a page. */
export default function Preview() {
  return (
    <div className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background" style={look}>
      <div className="relative h-4" aria-hidden="true">
        <Scenery scene="sea" className="absolute inset-0 size-full" />
      </div>
      <Footer copyright="© 2026 Acme" columns={short} socialLinks={socialLinks} className="hidden @md:block" />
      <Footer copyright="© 2026 Acme" columns={short.slice(0, 2)} className="@md:hidden" />
    </div>
  )
}
