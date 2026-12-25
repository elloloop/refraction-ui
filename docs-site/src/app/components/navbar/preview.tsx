import type * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Navbar } from '@refraction-ui/react-navbar'
import { Glyph } from '../cast'
import { Scenery } from '../scenery'

const links = [
  { label: 'Trips', href: '/trips' },
  { label: 'Guides', href: '/guides' },
  { label: 'Prices', href: '/prices' },
]

/** What the components page shows for Navbar: the first screen of a site with the bar on it. */
export default function Preview() {
  return (
    <div className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background">
      {/* The links are hidden on a phone, not in this small picture of a page. */}
      <Navbar
        variant="solid"
        className="static! [&_ul]:flex!"
        hideMenu
        style={{ '--rfr-navbar-height': '3rem' } as React.CSSProperties}
        links={links}
        currentPath="/guides"
        logo={
          <span className="flex items-center gap-2 text-sm font-semibold">
            <span className="flex size-6 items-center justify-center rounded-[calc(var(--radius)-2px)] bg-primary text-primary-foreground">
              <Glyph name="star" className="size-3.5" />
            </span>
            <span className="hidden @md:inline">Northwind</span>
          </span>
        }
        actions={
          <span className="hidden @md:contents">
            <Button size="sm">Book</Button>
          </span>
        }
      />
      <div className="relative h-32">
        <Scenery wide scene="dawn" className="absolute inset-0 size-full" />
        <div className="absolute start-4 top-1/2 -translate-y-1/2 rounded-[var(--radius)] bg-background/95 px-4 py-3">
          <p className="text-base font-semibold leading-tight text-foreground">Walk the coast in five days</p>
          <p className="mt-1 text-xs text-muted-foreground">Bags carried, beds booked.</p>
        </div>
      </div>
    </div>
  )
}
