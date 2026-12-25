'use client'

import { useLayoutEffect, useRef, type ReactNode } from 'react'
import Link from 'next/link'
import { TableOfContents } from '@refraction-ui/react-table-of-contents'
import { hrefOf, placeOf, type CatalogComponent } from '@/app/components/catalog'
import { Icon } from './icons'

const anchorOf = (text: string) =>
  text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')

function Neighbour({ component, direction }: { component?: CatalogComponent; direction: 'previous' | 'next' }) {
  if (!component) return <span />
  const next = direction === 'next'

  return (
    <Link
      href={hrefOf(component)}
      prefetch={false}
      rel={next ? 'next' : 'prev'}
      className={`group flex flex-col gap-0.5 rounded-[var(--card-radius,var(--radius))] border border-border px-4 py-3.5 transition-colors hover:bg-muted/50 ${next ? 'items-end text-right' : ''}`}
    >
      <span className="flex items-center gap-1.5 text-xs text-muted-foreground">
        {!next && <Icon name="back" width={13} height={13} />}
        {next ? 'Next' : 'Previous'}
        {next && <Icon name="arrow" width={13} height={13} />}
      </span>
      <span className="font-medium text-foreground">{component.name}</span>
    </Link>
  )
}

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
          <nav aria-label="Breadcrumb" className="mb-6 text-sm text-muted-foreground">
            <ol className="flex flex-wrap items-center gap-x-2">
              <li>
                <Link href="/components/" className="transition-colors hover:text-foreground">
                  Components
                </Link>
              </li>
              <li aria-hidden="true" className="text-muted-foreground/60">
                /
              </li>
              <li>
                <Link href={`/components/#${place.category.id}`} className="transition-colors hover:text-foreground">
                  {place.category.name}
                </Link>
              </li>
              <li aria-hidden="true" className="text-muted-foreground/60">
                /
              </li>
              <li aria-current="page" className="text-foreground">
                {place.component.name}
              </li>
            </ol>
          </nav>
        )}
        <div ref={article}>{children}</div>
        {place && (
          <nav aria-label="Components before and after" className="mt-20 grid grid-cols-2 gap-3 sm:gap-4">
            <Neighbour component={place.previous} direction="previous" />
            <Neighbour component={place.next} direction="next" />
          </nav>
        )}
      </div>
      <aside className="invisible sticky top-14 hidden max-h-[calc(100dvh-3.5rem)] self-start overflow-y-auto pb-10 pt-9 has-[a]:visible xl:block [scrollbar-width:none]">
        <p className="mb-2 text-sm font-medium text-foreground">On this page</p>
        <TableOfContents containerRef={article} selectors="section > h2" aria-label="On this page" />
      </aside>
    </div>
  )
}
