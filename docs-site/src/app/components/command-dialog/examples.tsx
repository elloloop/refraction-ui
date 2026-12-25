'use client'

import * as React from 'react'
import { CommandGroup, CommandList } from '@refraction-ui/react-command'
import {
  CommandDialog,
  type CommandDialogGroupData,
  type CommandDialogItemData,
} from '@refraction-ui/react-command-dialog'
import { Button } from '@refraction-ui/react-button'
import { Keycap } from '@refraction-ui/react-keycap'
import { Face, Glyph } from '../cast'
import { PalettePanel, PaletteResult } from './palette-panel'

interface CommandDialogExamplesProps {
  section: 'basic' | 'async' | 'no-shortcut'
}

/** Simulated network latency for the async example. */
const SEARCH_DELAY_MS = 600

const FILTERS = [
  { id: 'people', label: 'People' },
  { id: 'messages', label: 'Messages' },
  { id: 'files', label: 'Files' },
]

const GROUP_ORDER = ['people', 'messages', 'files']

const PEOPLE: CommandDialogItemData[] = [
  { id: 'p-ada', label: 'Ada Lovelace', description: 'Engineering', icon: <Face who="ada" /> },
  { id: 'p-alan', label: 'Alan Turing', description: 'Research', icon: <Face who="alan" /> },
  { id: 'p-grace', label: 'Grace Hopper', description: 'Platform', icon: <Face who="grace" /> },
  { id: 'p-katherine', label: 'Katherine Johnson', description: 'Orbits', icon: <Face who="katherine" /> },
]

const MESSAGES: CommandDialogItemData[] = [
  { id: 'm-launch', label: 'Launch checklist is ready for review', description: '#release · Ada', icon: <Face who="ada" /> },
  { id: 'm-standup', label: 'Standup moved to 10:30', description: '#general · Grace', icon: <Face who="grace" /> },
]

const FILES: CommandDialogItemData[] = [
  { id: 'f-plan', label: 'Plan for next year.pdf', description: 'Shared by Katherine', icon: <Glyph name="file" /> },
  { id: 'f-brand', label: 'Brand guidelines.pdf', description: 'Design', icon: <Glyph name="file" /> },
]

function matches(item: CommandDialogItemData, query: string) {
  const needle = query.trim().toLowerCase()
  if (!needle) return true
  return `${item.label} ${item.description ?? ''}`.toLowerCase().includes(needle)
}

/** The caller owns search: here a local filter, in an app a request. */
function searchWorkspace(query: string): CommandDialogGroupData[] {
  return [
    { id: 'people', heading: 'People', scope: 'people', items: PEOPLE.filter((i) => matches(i, query)) },
    { id: 'messages', heading: 'Messages', scope: 'messages', items: MESSAGES.filter((i) => matches(i, query)) },
    { id: 'files', heading: 'Files', scope: 'files', items: FILES.filter((i) => matches(i, query)) },
  ]
}

export function CommandDialogExamples({ section }: CommandDialogExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'async') return <AsyncExample />
  if (section === 'no-shortcut') return <NoShortcutExample />
  return null
}

function Picked({ item }: { item: CommandDialogItemData | null }) {
  return (
    <p className="text-sm text-muted-foreground" aria-live="polite">
      {item ? (
        <>
          You opened <span className="font-medium text-foreground">{item.label}</span>.
        </>
      ) : (
        'Nothing opened yet.'
      )}
    </p>
  )
}

/** What is typed in the picture of the open dialog. */
const PICTURE_QUERY = 'la'

function BasicExample() {
  const [open, setOpen] = React.useState(false)
  const [query, setQuery] = React.useState('')
  const [recents, setRecents] = React.useState<CommandDialogItemData[]>([{ ...FILES[0], scope: 'files' }])
  const [picked, setPicked] = React.useState<CommandDialogItemData | null>(null)

  return (
    <div className="space-y-6 rounded-xl border border-border bg-card p-4 sm:p-8">
      {/* A picture of the open dialog: the real one lies over the page and takes the focus. */}
      <div inert className="mx-auto max-w-lg">
        <PalettePanel query={PICTURE_QUERY} filters={['All', ...FILTERS.map(({ label }) => label)]}>
          <CommandList className="max-h-none">
            {searchWorkspace(PICTURE_QUERY).map((group) => (
              <CommandGroup key={group.id} heading={group.heading}>
                {group.items.map(({ id, label, description, icon }) => (
                  <PaletteResult key={id} query={PICTURE_QUERY} label={label} description={description} icon={icon} />
                ))}
              </CommandGroup>
            ))}
          </CommandList>
        </PalettePanel>
      </div>
      <div className="flex flex-col items-center gap-3 text-center">
        <Button onClick={() => setOpen(true)}>Open the real one</Button>
        <p className="text-sm text-muted-foreground">
          Or press <Keycap legend="Mod" size="sm" /> <Keycap legend="J" size="sm" />.
        </p>
        <Picked item={picked} />
      </div>
      {/* Mod+K belongs to the search in the header of this site, and one press opens one dialog. */}
      <CommandDialog
        open={open}
        onOpenChange={setOpen}
        shortcut="Mod+J"
        title="Search workspace"
        placeholder="Search people, messages and files…"
        filters={FILTERS}
        groups={searchWorkspace(query)}
        groupOrder={GROUP_ORDER}
        onQueryChange={setQuery}
        recentItems={recents}
        onRecentItemsChange={setRecents}
        onSelect={setPicked}
      />
    </div>
  )
}

function AsyncExample() {
  const [open, setOpen] = React.useState(false)
  const [query, setQuery] = React.useState('')
  const [loading, setLoading] = React.useState(false)
  const [groups, setGroups] = React.useState<CommandDialogGroupData[]>([])
  const [picked, setPicked] = React.useState<CommandDialogItemData | null>(null)
  const timer = React.useRef<ReturnType<typeof setTimeout> | undefined>(undefined)

  React.useEffect(() => () => clearTimeout(timer.current), [])

  const handleQueryChange = (next: string) => {
    setQuery(next)
    clearTimeout(timer.current)
    if (!next.trim()) {
      setLoading(false)
      setGroups([])
      return
    }
    setLoading(true)
    timer.current = setTimeout(() => {
      // Resolve out of display order on purpose: groupOrder keeps headings stable.
      setGroups(searchWorkspace(next).reverse())
      setLoading(false)
    }, SEARCH_DELAY_MS)
  }

  return (
    <div className="flex flex-wrap items-center gap-4 rounded-xl border border-border bg-card p-4 sm:p-8">
      <Button variant="outline" onClick={() => setOpen(true)}>
        Search the archive
      </Button>
      <CommandDialog
        open={open}
        onOpenChange={setOpen}
        shortcut={false}
        title="Search the archive"
        placeholder="Type to search…"
        filters={FILTERS}
        groups={groups}
        groupOrder={GROUP_ORDER}
        loading={loading}
        onQueryChange={handleQueryChange}
        emptyLabel={query.trim() ? 'No results found.' : 'Type a name, a message or a file.'}
        onSelect={setPicked}
      />
      <Picked item={picked} />
    </div>
  )
}

function NoShortcutExample() {
  const [open, setOpen] = React.useState(false)
  const [query, setQuery] = React.useState('')
  const [picked, setPicked] = React.useState<CommandDialogItemData | null>(null)

  return (
    <div className="flex flex-wrap items-center gap-4 rounded-xl border border-border bg-card p-4 sm:p-8">
      <Button variant="outline" onClick={() => setOpen(true)}>
        Jump to a person
      </Button>
      <CommandDialog
        open={open}
        onOpenChange={setOpen}
        shortcut={false}
        title="Jump to a person"
        placeholder="Find a teammate…"
        groups={[{ id: 'people', heading: 'People', items: PEOPLE.filter((i) => matches(i, query)) }]}
        onQueryChange={setQuery}
        onSelect={setPicked}
      />
      <Picked item={picked} />
    </div>
  )
}
