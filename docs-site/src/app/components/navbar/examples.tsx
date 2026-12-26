'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { Navbar } from '@refraction-ui/react-navbar'
import { Glyph } from '../cast'
import { Scenery } from '../scenery'

interface NavbarExamplesProps {
  section: 'basic' | 'variants' | 'icons'
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8'
const site = 'rounded-[var(--radius)] border border-border bg-background'

const pages = {
  '/trips': {
    label: 'Trips',
    title: 'Walk the coast in five days',
    text: 'Bags carried, beds booked. You walk from one harbour to the next, eleven miles on the longest day, and dinner is ready when you arrive.',
  },
  '/guides': {
    label: 'Guides',
    title: 'People who know the way',
    text: 'Every guide grew up within a day of the path. They know where the seals lie, which café opens early and when to wait for the tide.',
  },
  '/prices': {
    label: 'Prices',
    title: 'One price for all of it',
    text: 'Beds, breakfast, dinner and the van that takes your bags are included. You pay a fifth when you book and the rest a month before.',
  },
  '/journal': {
    label: 'Journal',
    title: 'Notes from the path',
    text: 'What walkers wrote on the way: the best swim of the week, a gate that sticks, and how to dry boots without a fire.',
  },
}

type Path = keyof typeof pages

const links = (Object.keys(pages) as Path[]).map((href) => ({ href, label: pages[href].label }))

const linksWithIcons = [
  { href: '/trips', label: 'Trips', icon: <Glyph name="calendar" /> },
  { href: '/guides', label: 'Guides', icon: <Glyph name="people" /> },
  { href: '/journal', label: 'Journal', icon: <Glyph name="file" /> },
]

const logo = (
  <span className="flex items-center gap-2 text-sm font-semibold text-foreground">
    <span className="flex size-6 items-center justify-center rounded-[calc(var(--radius)-2px)] bg-primary text-primary-foreground">
      <Glyph name="star" className="size-3.5" />
    </span>
    Northwind
  </span>
)

/** The links of an example change the example, and do not leave this page. */
function usePath(start: Path) {
  const [path, setPath] = React.useState<Path>(start)
  const onClick = (event: React.MouseEvent<HTMLElement>) => {
    const href = (event.target as Element).closest('a')?.getAttribute('href')
    if (!href) return
    event.preventDefault()
    setPath(href as Path)
  }
  return { path, onClick }
}

function Site() {
  const { path, onClick } = usePath('/trips')
  const { title, text } = pages[path]
  return (
    <div className={`h-72 overflow-y-auto ${site}`}>
      <Navbar links={links} currentPath={path} onClick={onClick} logo={logo} actions={<Button size="sm">Book</Button>} />
      <Scenery wide scene="dawn" className="h-40 w-full" />
      <div className="max-w-prose space-y-2 px-4 py-5">
        <p className="text-xl font-semibold leading-tight text-foreground">{title}</p>
        <p className="text-sm text-muted-foreground">{text}</p>
      </div>
    </div>
  )
}

const variants = ['solid', 'blur', 'gradient', 'transparent'] as const

function Variant({ variant }: { variant: (typeof variants)[number] }) {
  const { path, onClick } = usePath('/guides')
  return (
    <div className="min-w-0 space-y-2">
      <p className="font-mono text-xs text-muted-foreground">{variant}</p>
      <div className={`relative h-60 overflow-hidden md:h-36 ${site}`}>
        <Scenery wide scene="sea" className="absolute inset-0 size-full opacity-40" />
        <Navbar
          variant={variant}
          links={links.slice(0, 3)}
          currentPath={path}
          onClick={onClick}
          logo={logo}
          style={variant === 'transparent' ? ({ '--rfr-nav-fg': 'hsl(var(--foreground))' } as React.CSSProperties) : undefined}
        />
      </div>
    </div>
  )
}

function Icons() {
  const { path, onClick } = usePath('/guides')
  return (
    // On a phone the menu needs room below the bar.
    <div className={`overflow-hidden max-md:h-60 ${site}`}>
      <Navbar variant="solid" className="border-b-0!" links={linksWithIcons} currentPath={path} onClick={onClick} logo={logo} />
    </div>
  )
}

export function NavbarExamples({ section }: NavbarExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={frame}>
        <Site />
      </div>
    )
  }

  if (section === 'variants') {
    return (
      <div className={`${frame} grid gap-6 lg:grid-cols-2`}>
        {variants.map((variant) => (
          <Variant key={variant} variant={variant} />
        ))}
      </div>
    )
  }

  if (section === 'icons') {
    return (
      <div className={frame}>
        <Icons />
      </div>
    )
  }

  return null
}
