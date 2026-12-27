'use client'

import { useEffect } from 'react'
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { Sheet, SheetClose, SheetContent, SheetTitle } from '@refraction-ui/react-sheet'
import { Icon } from './icons'
import { GuideLinks } from './layouts/guide-links'
import { useMobileNav } from './mobile-nav-context'
import { ComponentLinks, ThemeLinks } from './sidebar'
import { isWithin, siteLinks } from './site-links'

/** What the part of the site that is open has in it. */
function SectionLinks({ pathname }: { pathname: string }) {
  if (isWithin(pathname, '/theme/')) return <ThemeLinks />
  if (isWithin(pathname, '/layouts/')) return <GuideLinks />
  return <ComponentLinks />
}

/** The menu of a small screen. */
export function MobileNav() {
  const pathname = usePathname() ?? '/'
  const { isOpen, setIsOpen } = useMobileNav()

  useEffect(() => setIsOpen(false), [pathname, setIsOpen])

  return (
    <Sheet open={isOpen} onOpenChange={setIsOpen}>
      <SheetContent
        side="left"
        data-scrolls=""
        className="w-[min(20rem,86vw)] overflow-y-auto overscroll-contain bg-background p-0 lg:hidden"
      >
        <div className="sticky top-0 z-10 flex h-14 items-center justify-between border-b border-border bg-background pl-6 pr-2">
          <SheetTitle className="text-base">Menu</SheetTitle>
          <SheetClose
            aria-label="Close the menu"
            className="inline-flex size-11 items-center justify-center rounded-[var(--button-radius)] text-muted-foreground transition-colors hover:bg-muted hover:text-foreground focus-visible:[outline-offset:-2px]"
          >
            <Icon name="close" width={18} height={18} />
          </SheetClose>
        </div>
        <nav aria-label="Site" className="p-3">
          <ul>
            {siteLinks.map(({ name, href, external }) => {
              const active = !external && isWithin(pathname, href)
              const className =
                'flex min-h-11 items-center gap-1.5 rounded-[calc(var(--radius)-2px)] px-3 text-[0.9375rem] font-medium text-foreground transition-colors hover:bg-muted aria-[current]:text-primary-text'
              return (
                <li key={name}>
                  {external ? (
                    <a href={href} className={className}>
                      {name}
                      <Icon name="outside" width={14} height={14} className="text-muted-foreground" />
                    </a>
                  ) : (
                    <Link href={href} aria-current={active ? 'true' : undefined} className={className}>
                      {name}
                    </Link>
                  )}
                </li>
              )
            })}
          </ul>
          <div className="mt-3 border-t border-border pt-3">
            <SectionLinks pathname={pathname} />
          </div>
        </nav>
      </SheetContent>
    </Sheet>
  )
}
