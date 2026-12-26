import type * as React from 'react'
import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import { CommandEmpty, CommandGroup, CommandList } from '@refraction-ui/react-command'
import { ArchiveIcon, CopyIcon, SettingsIcon } from '../dropdown-menu/icons'
import { CommandDialogExamples } from './examples'
import { PalettePanel, PaletteResult } from './palette-panel'

const meta = { title: 'Overlays/CommandDialog' }
export default meta

export const Basic = { render: () => <CommandDialogExamples section="basic" /> }
export const AsyncResults = {
  render: () => <CommandDialogExamples section="async" />,
}
export const WithoutShortcut = {
  render: () => <CommandDialogExamples section="no-shortcut" />,
}

const person = (initials: string) => (
  <Avatar size="xs">
    <AvatarFallback>{initials}</AvatarFallback>
  </Avatar>
)

const FILTERS = ['All', 'People', 'Messages', 'Files']

/** Open panels: before a search, with matches, searching, nothing found, long text, without filters. */
export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <PalettePanel className="w-96" placeholder="Search people, messages and files…" filters={FILTERS}>
        <CommandList>
          <CommandGroup heading="Recent">
            <PaletteResult label="Roadmap Q4.pdf" description="Shared by Alan" />
          </CommandGroup>
          <CommandGroup heading="People">
            <PaletteResult label="Ada Lovelace" description="Engineering" icon={person('AL')} />
            <PaletteResult label="Grace Hopper" description="Platform" icon={person('GH')} disabled />
          </CommandGroup>
        </CommandList>
      </PalettePanel>
      <PalettePanel className="w-96" query="al" filters={FILTERS}>
        <CommandList>
          <CommandGroup heading="People">
            <PaletteResult query="al" label="Alan Turing" description="Research" icon={person('AT')} />
          </CommandGroup>
          <CommandGroup heading="Messages">
            <PaletteResult query="al" label="Standup moved to 10:30" description="#general · Grace" />
            <PaletteResult
              query="al"
              label="Launch checklist for the quarterly planning documents is ready for review"
              description="#release-coordination-and-everything-around-it · Alan and nine more people"
            />
          </CommandGroup>
        </CommandList>
      </PalettePanel>
      <PalettePanel className="w-96" query="roadmap" filters={FILTERS} loading>
        <CommandList aria-busy>
          <CommandGroup heading="Files">
            <PaletteResult query="roadmap" label="Roadmap Q4.pdf" description="Shared by Alan" />
          </CommandGroup>
        </CommandList>
      </PalettePanel>
      <PalettePanel className="w-96" query="invoice" filters={FILTERS}>
        <CommandList>
          <CommandEmpty>No results found.</CommandEmpty>
        </CommandList>
      </PalettePanel>
      <PalettePanel className="w-72" placeholder="Jump to a setting…">
        <CommandList>
          <CommandGroup>
            <PaletteResult label="Settings" icon={<SettingsIcon className="size-4" />} />
            <PaletteResult label="Duplicate" icon={<CopyIcon className="size-4" />} />
            <PaletteResult label="Archive" icon={<ArchiveIcon className="size-4" />} />
          </CommandGroup>
        </CommandList>
      </PalettePanel>
    </div>
  ),
}

/** A brand's own command dialog, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-dialog-radius': '0px',
        '--rfr-dialog-border-width': '2px',
        '--rfr-dialog-border': 'hsl(var(--foreground))',
        '--rfr-dialog-shadow': '0.5rem 0.5rem 0 hsl(var(--foreground))',
        '--rfr-command-field-height': '3.5rem',
        '--rfr-command-field-font-size': '1.125rem',
        '--rfr-command-dialog-chip-radius': '0px',
        '--rfr-command-dialog-chip-height': '2.25rem',
        '--rfr-command-dialog-chip-padding-x': '1rem',
        '--rfr-command-dialog-chip-gap': '0px',
        '--rfr-command-dialog-chip-font-size': '0.875rem',
        '--rfr-command-dialog-chip-border': 'hsl(var(--foreground))',
        '--rfr-command-dialog-chip-border-selected': 'hsl(var(--foreground))',
        '--rfr-command-dialog-chip-bg-selected': 'hsl(var(--foreground))',
        '--rfr-command-dialog-chip-fg-selected': 'hsl(var(--background))',
        '--rfr-command-dialog-description-font-size': '0.875rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--foreground))',
        '--rfr-menu-item-fg-active': 'hsl(var(--background))',
        '--rfr-menu-item-radius': '0px',
        '--rfr-menu-item-padding-y': '0.625rem',
        '--rfr-menu-separator-bg': 'hsl(var(--foreground))',
      } as React.CSSProperties}
    >
      <PalettePanel className="w-96" placeholder="Find anything" filters={['All', 'People', 'Files']}>
        <CommandList>
          <CommandGroup heading="People">
            <PaletteResult label="Ada Lovelace" description="Engineering" />
            <PaletteResult label="Grace Hopper" description="Platform" />
          </CommandGroup>
        </CommandList>
      </PalettePanel>
    </div>
  ),
}
