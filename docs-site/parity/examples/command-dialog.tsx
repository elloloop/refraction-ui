import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { CommandDialog, type CommandDialogGroupData } from '@refraction-ui/react-command-dialog'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const groups: CommandDialogGroupData[] = [
  {
    id: 'pages',
    heading: 'Pages',
    scope: 'pages',
    items: [
      { id: 'dashboard', label: 'Dashboard', description: 'Numbers for this week', icon: <Plus /> },
      { id: 'projects', label: 'Projects', icon: <Mail /> },
      { id: 'settings', label: 'Settings' },
    ],
  },
  {
    id: 'people',
    heading: 'People',
    scope: 'people',
    items: [
      { id: 'ada', label: 'Ada Lovelace', description: 'Analysis team' },
      { id: 'grace', label: 'Grace Hopper', description: 'Away until Friday', disabled: true },
    ],
  },
]

const long: CommandDialogGroupData[] = [
  {
    id: 'long',
    heading: 'Notes with a heading that goes on much further than one line of a narrow window can hold',
    items: [
      { id: 'n', label: 'Notes on the analytical engine, with every table and the whole of the second pass', description: 'Last changed by Ada Lovelace on the third of March, after the meeting with the analysis team' },
      ...Array.from({ length: 12 }, (_, i) => ({ id: `n${i}`, label: `Note number ${i + 1}` })),
    ],
  },
]

const search = (query: string) => {
  const q = query.trim().toLowerCase()
  return groups.map((group) => ({ ...group, items: group.items.filter((item) => `${item.label} ${item.description ?? ''}`.toLowerCase().includes(q)) }))
}

const Palette = ({ kind }: { kind: 'grouped' | 'filters' | 'loading' | 'error' | 'long' }) => {
  const [open, setOpen] = React.useState(false)
  const [query, setQuery] = React.useState('')
  const [last, setLast] = React.useState('Nothing opened')
  const shown = kind === 'long' ? long : kind === 'loading' || kind === 'error' ? groups : search(query)
  return (
    <div className="flex flex-col items-start gap-4">
      <p>{last}</p>
      <Button variant="outline" onClick={() => setOpen(true)}>Search</Button>
      <CommandDialog
        open={open}
        onOpenChange={setOpen}
        groups={shown}
        onQueryChange={setQuery}
        onSelect={(item) => setLast(`Opened ${item.label}`)}
        filters={kind === 'filters' ? [{ id: 'pages', label: 'Pages' }, { id: 'people', label: 'People' }] : undefined}
        loading={kind === 'loading' && query !== ''}
        error={kind === 'error' && query !== ''}
      />
    </div>
  )
}

const examples: Examples = {
  grouped: () => <Palette kind="grouped" />,
  filters: () => <Palette kind="filters" />,
  loading: () => <Palette kind="loading" />,
  error: () => <Palette kind="error" />,
  'long-text': () => <Palette kind="long" />,
}

export default examples
