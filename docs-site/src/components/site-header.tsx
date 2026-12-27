'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { ComponentSearch } from './component-search'
import { Icon, Mark } from './icons'
import { ModeToggle } from './mode-toggle'
import { useMobileNav } from './mobile-nav-context'
import { isIndex, isWithin, siteLinks } from './site-links'
import { ThemeSwitcher } from './theme-switcher'

export function SiteHeader() {
  const pathname = usePathname() ?? '/'
  const { isOpen, setIsOpen } = useMobileNav()

  return (
    <header className="sticky top-0 z-40 border-b border-border bg-background">
      <div className="flex h-14 items-center gap-2 px-3 max-[359px]:gap-1 max-[359px]:px-2 sm:px-6 lg:px-10">
        <button
          type="button"
          onClick={() => setIsOpen(true)}
          aria-label="Open the menu"
          aria-haspopup="dialog"
          aria-expanded={isOpen}
          className="inline-flex size-10 items-center justify-center rounded-[var(--button-radius)] text-foreground transition-colors hover:bg-muted lg:hidden"
        >
          <Icon name="menu" width={20} height={20} />
        </button>

        <Link
          href="/"
          className="mr-2 flex items-center gap-2 rounded-[calc(var(--radius)-2px)] px-1 py-1 text-foreground max-[359px]:mr-0 sm:mr-4 lg:-ml-1"
        >
          <Mark />
          <span className="text-[0.9375rem] font-semibold tracking-tight max-[420px]:sr-only">Refraction</span>
        </Link>

        <nav aria-label="Main" className="hidden lg:block">
          <ul className="flex items-center gap-1 lg:max-xl:gap-0">
            {siteLinks.map(({ name, href, external }) => {
              const active = !external && isWithin(pathname, href)
              const className = `flex h-9 items-center gap-1 rounded-[calc(var(--radius)-2px)] px-3 text-sm transition-colors hover:text-foreground lg:max-xl:px-2 ${
                active ? 'font-medium text-foreground' : 'text-muted-foreground'
              }`
              return (
                <li key={name}>
                  {external ? (
                    <a href={href} className={className}>
                      {name}
                      <Icon name="outside" width={13} height={13} />
                    </a>
                  ) : (
                    <Link href={href} aria-current={active ? 'page' : undefined} className={className}>
                      {name}
                    </Link>
                  )}
                </li>
              )
            })}
          </ul>
        </nav>

        <div className="ml-auto flex items-center gap-2 max-[359px]:gap-1">
          {/* The index has its own search, in the page. */}
          {!isIndex(pathname) && <ComponentSearch />}
          <ThemeSwitcher />
          <ModeToggle />
        </div>
      </div>
    </header>
  )
}
