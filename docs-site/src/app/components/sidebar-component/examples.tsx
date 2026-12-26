'use client'

import * as React from 'react'
import { Sidebar, type SidebarSection } from '@refraction-ui/react-sidebar'
import { Letter } from '../cast'

function Icon({ path }: { path: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.75"
      strokeLinecap="round"
      strokeLinejoin="round"
      className="size-full"
    >
      <path d={path} />
    </svg>
  )
}

/** The navigation of an app: what is used all day, and the rest under a heading. */
export const workspace = [
  {
    items: [
      { label: 'Home', href: '/home', icon: <Icon path="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z" /> },
      { label: 'Inbox', href: '/inbox', icon: <Icon path="M3 13h5l1.5 3h5L16 13h5M5 5h14l2 8v6a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1v-6z" /> },
      { label: 'Calendar', href: '/calendar', icon: <Icon path="M4 6h16v14H4zM4 10h16M8 3v4M16 3v4" /> },
    ],
  },
  {
    title: 'Workspace',
    items: [
      { label: 'Projects', href: '/projects', icon: <Icon path="M3 6a1 1 0 0 1 1-1h5l2 2.5h9a1 1 0 0 1 1 1V18a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z" /> },
      { label: 'People', href: '/people', icon: <Icon path="M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4.5 20a7.5 7.5 0 0 1 15 0" /> },
    ],
  },
]

/** The pages of a guide: words alone, every section with its heading. */
export const documentation = [
  {
    title: 'Getting started',
    items: [
      { label: 'Introduction', href: '/intro' },
      { label: 'Installation', href: '/install' },
    ],
  },
  {
    title: 'Components',
    items: [
      { label: 'Button', href: '/components/button' },
      { label: 'Input', href: '/components/input' },
      { label: 'Dialog', href: '/components/dialog' },
    ],
  },
]

/** Projects with pages of their own below it. */
const nested: SidebarSection<React.ReactNode>[] = workspace.map((section) => ({
  ...section,
  items: section.items.map((item) =>
    item.href === '/projects'
      ? {
          ...item,
          children: [
            { label: 'Moorings', href: '/projects/moorings' },
            { label: 'Dredging', href: '/projects/dredging' },
            { label: 'Archive', href: '/projects/archive' },
          ],
        }
      : item,
  ),
}))

/** What each of those links opens: a line, and rows with something at their end. */
const pages: Record<string, { line: string; rows?: [string, string][] }> = {
  '/home': { line: 'Three things for today.', rows: [['Send the harbour report', '10:00'], ['Call the crane people', '11:30'], ['Read the tide tables', '16:00']] },
  '/calendar': { line: 'Thursday, 15 October', rows: [['Walk along the pier', '07:00'], ['Planning with the crew', '10:30'], ['Spring tide', '11:20']] },
  '/projects': { line: 'Two are waiting for you.', rows: [['East light', 'Done'], ['New moorings', 'In review'], ['Dredging', 'From Tuesday']] },
  '/projects/moorings': { line: 'Twelve new rings along the quay.', rows: [['Rings', 'Delivered'], ['Divers', 'Monday']] },
  '/projects/dredging': { line: 'From Tuesday, on the ebb.', rows: [['Permit', 'Granted'], ['Barge', 'On its way']] },
  '/projects/archive': { line: 'What is done, by year.', rows: [['East light', '2025'], ['Slipway', '2024']] },
  '/people': { line: 'Everyone at the harbour office.', rows: [['Grace Hopper', 'Office'], ['Alan Turing', 'Tides'], ['Margaret Hamilton', 'Lights']] },
  '/intro': { line: 'What the parts are, and how they fit together.' },
  '/install': { line: 'One package for React, and one for Astro.' },
  '/components/button': { line: 'Starts something: sends a form, opens a dialog, adds a row.' },
  '/components/input': { line: 'One line of text, with a label that says what goes in.' },
  '/components/dialog': { line: 'A question that has to be answered before anything else.' },
}

/** The page a link of the sidebars above opens. */
function Page({ path }: { path: string }) {
  const sections: SidebarSection<React.ReactNode>[] = [...nested, ...documentation]
  const { label } = sections
    .flatMap(({ items }) => items)
    .flatMap((item) => [item, ...(item.children ?? [])])
    .find(({ href }) => href === path)!
  return (
    <div className="min-w-0 flex-1 p-4 sm:p-6">
      <p className="mb-1 font-semibold text-foreground">{label}</p>
      {path === '/inbox' ? (
        <>
          <Letter who="grace" line="Parts arrived. I put them in the shed." meta="09:12" />
          <Letter who="alan" line="Table for six tonight?" meta="08:40" />
          <Letter who="ada" line="Your notes on the east light" meta="Tue" />
          <Letter who="katherine" line="The numbers for October" meta="Mon" />
        </>
      ) : (
        <>
          <p className="mb-3 text-sm text-muted-foreground">{pages[path].line}</p>
          {pages[path].rows?.map(([name, end]) => (
            <p key={name} className="flex justify-between gap-3 border-t border-border py-2 text-sm text-foreground">
              <span className="min-w-0 truncate">{name}</span>
              <span className="shrink-0 text-muted-foreground">{end}</span>
            </p>
          ))}
        </>
      )}
    </div>
  )
}

/** A window for a sidebar, with a page beside it. */
export function SidebarFrame({
  children,
  path = '/inbox',
  className = 'h-80',
}: {
  children: React.ReactNode
  path?: string
  className?: string
}) {
  return (
    <div className={`flex overflow-hidden rounded-lg border border-border bg-background ${className}`}>
      {children}
      <Page path={path} />
    </div>
  )
}

/** A sidebar whose links open their page here, in the window. */
function SidebarDemo({ start, ...props }: { start: string } & Omit<React.ComponentProps<typeof Sidebar>, 'currentPath' | 'onClick'>) {
  const [currentPath, setCurrentPath] = React.useState(start)
  return (
    <SidebarFrame path={currentPath}>
      <Sidebar
        {...props}
        currentPath={currentPath}
        onClick={(event) => {
          const link = (event.target as Element).closest('a')
          if (!link) return
          event.preventDefault()
          setCurrentPath(link.pathname)
        }}
      />
    </SidebarFrame>
  )
}

interface SidebarExamplesProps {
  section: 'basic' | 'collapsed' | 'words' | 'nested'
}

export function SidebarExamples({ section }: SidebarExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      {section === 'basic' && <SidebarDemo sections={workspace} start="/inbox" className="flex! w-40 sm:w-60" />}
      {section === 'collapsed' && <SidebarDemo sections={workspace} start="/calendar" collapsed className="flex!" />}
      {section === 'nested' && <SidebarDemo sections={nested} start="/projects/dredging" className="flex! w-40 sm:w-60" />}
      {section === 'words' && (
        <SidebarDemo sections={documentation} start="/components/button" className="flex! w-40 sm:w-60" />
      )}
    </div>
  )
}
