'use client'

import { useLayoutEffect, useRef, type ReactNode } from 'react'
import { TableOfContents } from '@refraction-ui/react-table-of-contents'
import { hrefOf, placeOf, type CatalogComponent } from '@/app/components/catalog'
import { BeforeAndAfter } from './before-and-after'
import { Breadcrumb } from './breadcrumb'

const anchorOf = (text: string) =>
  text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')

const pageOf = (component?: CatalogComponent) => component && { name: component.name, href: hrefOf(component) }

/** What every component page has around it: where it is, what is on it, and where to go on to. */
export function ComponentFrame({ slug, children }: { slug: string; children: ReactNode }) {
  const article = useRef<HTMLDivElement>(null)
  const place = placeOf(slug)

  // Before the list beside the page looks for headings, so that it finds each with an anchor.
  useLayoutEffect(() => {
    const taken = new Set<string>()
    for (const heading of article.current?.querySelectorAll('section > h2') ?? []) {
      let id = heading.id || anchorOf(heading.textContent ?? '')
      while (taken.has(id)) id += '-2'
      taken.add(id)
      heading.id = id
    }
    const asked = decodeURIComponent(window.location.hash.slice(1))
    if (taken.has(asked)) document.getElementById(asked)?.scrollIntoView({ behavior: 'instant' })
  }, [])

  return (
    // The column beside the text has its place before it arrives, so that the text does not move.
    <div className="grid min-w-0 flex-1 grid-cols-[minmax(0,1fr)] gap-16 xl:grid-cols-[minmax(0,1fr)_12rem]">
      <div className="w-full max-w-[52rem] pb-20 pt-8 lg:mx-auto">
        {place && (
          <Breadcrumb
            trail={[
              { name: 'Components', href: '/components/' },
              { name: place.category.name, href: `/components/#${place.category.id}` },
            ]}
            here={place.component.name}
          />
        )}
        <div ref={article} data-component-page>{children}</div>
        {place && (
          <BeforeAndAfter label="Components before and after" previous={pageOf(place.previous)} next={pageOf(place.next)} />
        )}
      </div>
      <aside className="invisible sticky top-14 hidden max-h-[calc(100dvh-3.5rem)] self-start overflow-y-auto pb-10 pt-9 has-[a]:visible xl:block [scrollbar-width:none]">
        <p className="mb-2 text-sm font-medium text-foreground">On this page</p>
        <TableOfContents containerRef={article} selectors="section > h2" aria-label="On this page" />
      </aside>
    </div>
  )
}
