'use client'

import { useState, type CSSProperties, type ReactNode } from 'react'
import {
  MobileNav,
  MobileNavTrigger,
  MobileNavContent,
  MobileNavLink,
} from '@refraction-ui/react-mobile-nav'

interface MobileNavExamplesProps {
  section: 'basic' | 'controlled'
}

export const links = [
  { href: '#home', label: 'Home' },
  { href: '#classes', label: 'Classes' },
  { href: '#shop', label: 'Shop' },
  { href: '#visit', label: 'Visit' },
]

/** A narrow page: its bar holds the button, and the panel opens below it. */
export function Page({ children, className = '', style }: { children: ReactNode; className?: string; style?: CSSProperties }) {
  return (
    <div
      className={`mx-auto w-full max-w-xs overflow-hidden rounded-[var(--radius)] border border-border bg-background ${className}`}
      style={style}
    >
      {children}
      <div className="space-y-1.5 px-4 py-6">
        <p className="text-lg font-semibold leading-snug text-foreground">Throw your first bowl</p>
        <p className="text-sm text-muted-foreground">
          Evening classes at the wheel, eight people at a time. Clay, glaze and firing are included.
        </p>
      </div>
    </div>
  )
}

/** The bar of that page. */
export function Bar({ children }: { children: ReactNode }) {
  return (
    <div className="flex items-center justify-between border-b border-border py-1.5 ps-4 pe-1.5">
      <span className="text-sm font-semibold text-foreground">Kiln Street Pottery</span>
      {children}
    </div>
  )
}

export function MobileNavExamples({ section }: MobileNavExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <Page>
          <MobileNav defaultOpen>
            <Bar>
              <MobileNavTrigger />
            </Bar>
            <MobileNavContent>
              {links.map((l, index) => (
                <MobileNavLink key={l.href} href={l.href} aria-current={index === 0 ? 'page' : undefined}>
                  {l.label}
                </MobileNavLink>
              ))}
            </MobileNavContent>
          </MobileNav>
        </Page>
      </div>
    )
  }

  if (section === 'controlled') {
    return <ControlledExample />
  }

  return null
}

function ControlledExample() {
  const [open, setOpen] = useState(false)

  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <Page>
        <MobileNav open={open} onOpenChange={setOpen}>
          <Bar>
            <MobileNavTrigger />
          </Bar>
          <MobileNavContent>
            {links.map((l) => (
              <MobileNavLink key={l.href} href={l.href} onClick={() => setOpen(false)}>
                {l.label}
              </MobileNavLink>
            ))}
          </MobileNavContent>
        </MobileNav>
      </Page>
      <p className="mt-4 text-center text-sm text-muted-foreground">
        Menu is <code className="rounded-sm bg-muted px-1 font-mono text-xs">{open ? 'open' : 'closed'}</code>
      </p>
    </div>
  )
}
