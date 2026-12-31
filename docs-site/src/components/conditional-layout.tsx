'use client'

import { useEffect, useRef, type ReactNode } from 'react'
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { restoreSiteTheme } from '@/lib/site-theme'
import { ComponentFrame } from './component-frame'
import { Mark } from './icons'
import { GuideLinks } from './layouts/guide-links'
import { MobileNav } from './mobile-nav'
import { ComponentLinks, Sidebar, ThemeLinks } from './sidebar'
import { SiteHeader } from './site-header'
import { guideIdOf, isIndex, isScreenAlone, isWithin, slugOf, withSlash } from './site-links'

const columns = 'mx-auto flex gap-10 px-4 sm:px-6 lg:px-10'
const width = `${columns} max-w-[90rem]`
/** For a page that shows a whole screen. */
const roomyWidth = `${columns} max-w-[100rem]`

/** The room each kind of page needs: the gallery takes it all, a text only what reads well. */
function Page({ pathname, children }: { pathname: string; children: ReactNode }) {
  const slug = slugOf(pathname)

  if (isIndex(pathname) || withSlash(pathname) === '/layouts/') return <main id="content">{children}</main>

  if (slug) {
    return (
      <div className={width}>
        <Sidebar label="Components">
          <ComponentLinks />
        </Sidebar>
        <main id="content" className="flex min-w-0 flex-1">
          <ComponentFrame key={slug} slug={slug}>
            {children}
          </ComponentFrame>
        </main>
      </div>
    )
  }

  if (guideIdOf(pathname)) {
    return (
      <div className={roomyWidth}>
        <Sidebar label="Layouts">
          <GuideLinks />
        </Sidebar>
        <main id="content" className="min-w-0 flex-1 pb-20 pt-8">
          {children}
        </main>
      </div>
    )
  }

  if (isWithin(pathname, '/theme/')) {
    return (
      <div className={width}>
        <Sidebar label="Theme">
          <ThemeLinks />
        </Sidebar>
        <main id="content" className="mx-auto min-w-0 max-w-4xl flex-1 py-8 md:py-12">{children}</main>
      </div>
    )
  }

  return <main id="content" className="mx-auto max-w-5xl px-4 py-8 sm:px-6 md:py-12 lg:px-10">{children}</main>
}

export function SiteFrame({ children }: { children: ReactNode }) {
  const pathname = usePathname() ?? '/'
  // An example is a product of its own, with its own look and no frame around it.
  const isExample = pathname.startsWith('/examples/') && pathname !== '/examples/'
  const setsTheme = isWithin(pathname, '/theme/') && withSlash(pathname) !== '/theme/editor/'
  const mounted = useRef(false)

  useEffect(() => {
    // The playground draws the page itself, also while the reader is on the pages beside it.
    if (!setsTheme) restoreSiteTheme({ clear: mounted.current })
    mounted.current = true
  }, [setsTheme])

  // Seen in a frame of another page, or in a window of its own.
  if (isScreenAlone(pathname)) return children

  if (isExample) {
    return (
      <div className="min-h-screen w-full">
        {children}
        <Link
          href="/"
          className="fixed bottom-4 left-4 z-50 flex items-center gap-1.5 rounded-full border border-border bg-background px-3 py-1.5 text-xs text-muted-foreground transition-colors hover:text-foreground"
        >
          <Mark width={14} height={14} />
          Built with Refraction UI
        </Link>
      </div>
    )
  }

  return (
    <>
      <a
        href="#content"
        className="sr-only z-50 rounded-[var(--button-radius)] bg-background px-4 py-2 text-sm font-medium text-foreground focus:not-sr-only focus:fixed focus:left-4 focus:top-2"
      >
        Skip to the content
      </a>
      <SiteHeader />
      <MobileNav />
      <Page pathname={pathname}>{children}</Page>
    </>
  )
}
