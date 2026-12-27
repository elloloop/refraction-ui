'use client'

import { useEffect, useRef, useState, type RefObject } from 'react'
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { categories, hrefOf, placeOf } from '@/app/components/catalog'
import { Icon } from './icons'
import { slugOf, themeLinks, withSlash } from './site-links'

const rowClass =
  'relative flex min-h-8 items-center rounded-[calc(var(--radius)-2px)] px-3 py-1 text-sm text-muted-foreground transition-colors hover:text-foreground max-lg:min-h-10 aria-[current]:bg-muted aria-[current]:font-medium aria-[current]:text-foreground'

/** A row under the name of its group, with a mark at the page being read. */
export const childRowClass = `${rowClass} pl-6 before:absolute before:left-3 before:h-3.5 before:w-[3px] before:-skew-x-[14deg] before:bg-primary before:opacity-0 aria-[current]:before:opacity-100`

/** Scrolls a list of links to the page being read. */
export function useCurrentInView(list: RefObject<HTMLElement | null>, current?: string) {
  useEffect(() => {
    const link = list.current?.querySelector<HTMLElement>('[aria-current="page"]')
    const box = link?.closest<HTMLElement>('[data-scrolls]')
    if (!link || !box) return
    const { top, bottom } = link.getBoundingClientRect()
    const frame = box.getBoundingClientRect()
    if (top < frame.top + 40 || bottom > frame.bottom - 40) box.scrollTop += top - frame.top - frame.height / 3
  }, [list, current])
}

/** Every component by category, with the one being read in view. */
export function ComponentLinks() {
  const slug = slugOf(usePathname() ?? '/')
  const here = slug ? placeOf(slug)?.category.id : undefined
  const [open, setOpen] = useState<string[]>(here ? [here] : [])
  const list = useRef<HTMLUListElement>(null)

  useEffect(() => {
    if (here) setOpen((ids) => (ids.includes(here) ? ids : [...ids, here]))
  }, [here])

  useCurrentInView(list, slug)

  return (
    <ul ref={list} className="space-y-0.5">
      {categories.map(({ id, name, components }) => {
        const shown = open.includes(id)
        return (
          <li key={id}>
            <button
              type="button"
              aria-expanded={shown}
              onClick={() => setOpen(shown ? open.filter((other) => other !== id) : [...open, id])}
              className="flex min-h-9 w-full items-center gap-2 rounded-[calc(var(--radius)-2px)] px-3 text-left text-sm font-medium text-foreground transition-colors hover:bg-muted max-lg:min-h-11"
            >
              <span className="flex-1">{name}</span>
              <span className="text-xs font-normal tabular-nums text-muted-foreground">{components.length}</span>
              <Icon
                name="chevron"
                width={14}
                height={14}
                className={`text-muted-foreground transition-transform duration-200 motion-reduce:transition-none ${shown ? '' : '-rotate-90'}`}
              />
            </button>
            {shown && (
              <ul className="mb-3 mt-0.5">
                {components.map((component) => (
                  <li key={component.slug}>
                    <Link
                      href={hrefOf(component)}
                      prefetch={false}
                      aria-current={component.slug === slug ? 'page' : undefined}
                      className={childRowClass}
                    >
                      {component.name}
                    </Link>
                  </li>
                ))}
              </ul>
            )}
          </li>
        )
      })}
    </ul>
  )
}

export function ThemeLinks() {
  const pathname = withSlash(usePathname() ?? '/')

  return (
    <ul className="space-y-0.5">
      {themeLinks.map(({ name, href }) => (
        <li key={href}>
          <Link href={href} aria-current={pathname === href ? 'page' : undefined} className={rowClass}>
            {name}
          </Link>
        </li>
      ))}
    </ul>
  )
}

/** Beside the page on a wide screen. */
export function Sidebar({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <aside className="sticky top-14 hidden h-[calc(100dvh-3.5rem)] w-60 shrink-0 self-start lg:block">
      <nav
        aria-label={label}
        data-scrolls=""
        className="-ml-3 h-full overflow-y-auto pb-10 pr-4 pt-8 [scrollbar-color:hsl(var(--border))_transparent] [scrollbar-width:thin]"
      >
        {children}
      </nav>
    </aside>
  )
}
