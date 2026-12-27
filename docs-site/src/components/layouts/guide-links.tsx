'use client'

import { useRef } from 'react'
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { families, hrefOf, rules, type Guide } from '@/app/layouts/guides'
import { childRowClass, useCurrentInView } from '../sidebar'
import { guideIdOf } from '../site-links'

const groups: { id: string; name: string; guides: Guide[] }[] = [
  ...families.map(({ id, name, layouts }) => ({ id, name, guides: layouts })),
  { id: 'rules', name: 'Arrange a product', guides: rules },
]

/** Every layout by family and every rule, with the one being read in view. */
export function GuideLinks() {
  const current = guideIdOf(usePathname() ?? '/')
  const list = useRef<HTMLUListElement>(null)
  useCurrentInView(list, current)

  return (
    <ul ref={list} className="space-y-4">
      {groups.map(({ id, name, guides }) => (
        <li key={id}>
          <Link
            href={`/layouts/#${id}`}
            className="flex min-h-8 items-center rounded-[calc(var(--radius)-2px)] px-3 text-sm font-medium text-foreground transition-colors hover:bg-muted max-lg:min-h-11"
          >
            {name}
          </Link>
          <ul className="mt-0.5">
            {guides.map((guide) => (
              <li key={guide.id}>
                <Link
                  href={hrefOf(guide)}
                  prefetch={false}
                  aria-current={guide.id === current ? 'page' : undefined}
                  className={childRowClass}
                >
                  {guide.title}
                </Link>
              </li>
            ))}
          </ul>
        </li>
      ))}
    </ul>
  )
}
