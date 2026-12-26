'use client'

import * as React from 'react'
import { BottomNav, type BottomNavTab } from '@refraction-ui/react-bottom-nav'
import { Scenery } from '../scenery'

interface BottomNavExamplesProps {
  section: 'basic'
}

function Icon({ path, filled = false }: { path: string; filled?: boolean }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill={filled ? 'currentColor' : 'none'}
      stroke="currentColor"
      strokeWidth="1.75"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <path d={path} />
    </svg>
  )
}

const home = 'M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z'
const search = 'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM20 20l-4-4'
const inbox = 'M3 13h5l1.5 3h5L16 13h5M5 5h14l2 8v6a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1v-6z'
const person = 'M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0z'

export const tabs: BottomNavTab[] = [
  { label: 'Home', href: '/', icon: <Icon path={home} />, activeIcon: <Icon path={home} filled /> },
  { label: 'Search', href: '/search', icon: <Icon path={search} /> },
  { label: 'Inbox', href: '/inbox', icon: <Icon path={inbox} />, count: 3 },
  { label: 'Profile', href: '/profile', icon: <Icon path={person} />, activeIcon: <Icon path={person} filled /> },
]

/** The bar is for phones and fixed to the screen; in a picture of a phone it stays inside and shows at every width. */
export const inFrame: React.CSSProperties = { display: 'block', position: 'relative' }

/** The foot of a phone, with a page above the bar. */
export function Phone({ children, style }: { children: React.ReactNode; style?: React.CSSProperties }) {
  return (
    <div
      className="w-full max-w-sm overflow-hidden rounded-b-[2rem] rounded-t-[var(--card-radius,var(--radius))] border border-border bg-background"
      style={style}
    >
      <Scenery wide scene="sea" className="h-32 w-full" />
      <div className="px-5 pb-5 pt-4">
        <p className="text-base font-semibold text-foreground">Three days by the water</p>
        <p className="mt-1 text-sm text-muted-foreground">Pack light, take the early ferry and leave a day for nothing.</p>
      </div>
      {children}
    </div>
  )
}

/** A tab changes the page here, instead of leaving this one. */
function PhoneNav() {
  const [path, setPath] = React.useState('/')
  return (
    <BottomNav
      tabs={tabs}
      currentPath={path}
      style={inFrame}
      onClick={(event) => {
        const link = (event.target as HTMLElement).closest('a')
        if (!link) return
        event.preventDefault()
        setPath(link.getAttribute('href')!)
      }}
    />
  )
}

export function BottomNavExamples({ section }: BottomNavExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="flex justify-center rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <Phone>
          <PhoneNav />
        </Phone>
      </div>
    )
  }

  return null
}
