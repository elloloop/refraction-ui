import { Fragment } from 'react'
import Link from 'next/link'

/** Where a page is on the site. */
export function Breadcrumb({ trail, here }: { trail: { name: string; href: string }[]; here: string }) {
  return (
    <nav aria-label="Breadcrumb" className="mb-6 text-sm text-muted-foreground">
      <ol className="flex flex-wrap items-center gap-x-2">
        {trail.map(({ name, href }) => (
          <Fragment key={href}>
            <li>
              <Link href={href} className="transition-colors hover:text-foreground">
                {name}
              </Link>
            </li>
            <li aria-hidden="true" className="text-muted-foreground/60">
              /
            </li>
          </Fragment>
        ))}
        <li aria-current="page" className="text-foreground">
          {here}
        </li>
      </ol>
    </nav>
  )
}
