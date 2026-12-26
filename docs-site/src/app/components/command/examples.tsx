'use client'

import * as React from 'react'
import {
  Command,
  CommandInput,
  CommandList,
  CommandEmpty,
  CommandGroup,
  CommandItem,
  CommandSeparator,
  CommandShortcut,
} from '@refraction-ui/react-command'
import { ArchiveIcon, CopyIcon, LinkIcon, PencilIcon, SettingsIcon, UserIcon } from '../dropdown-menu/icons'
import { paletteClass } from './palette'

interface CommandExamplesProps {
  section: 'basic'
}

export function CommandExamples({ section }: CommandExamplesProps) {
  const [chosen, setChosen] = React.useState<string | null>(null)

  if (section === 'basic') {
    return (
      <div className="space-y-4 rounded-xl border border-border bg-card p-4 sm:p-8">
        <div className="mx-auto max-w-md">
          <Command className={paletteClass}>
            <CommandInput placeholder="Type a command or search…" aria-label="Command" />
            <CommandList>
              <CommandEmpty>No results found.</CommandEmpty>
              <CommandGroup heading="Document">
                <CommandItem value="Rename" onSelect={() => setChosen('Rename')}>
                  <PencilIcon />
                  Rename
                  <CommandShortcut>⌘R</CommandShortcut>
                </CommandItem>
                <CommandItem value="Duplicate" onSelect={() => setChosen('Duplicate')}>
                  <CopyIcon />
                  Duplicate
                  <CommandShortcut>⌘D</CommandShortcut>
                </CommandItem>
                <CommandItem value="Copy link" onSelect={() => setChosen('Copy link')}>
                  <LinkIcon />
                  Copy link
                </CommandItem>
                <CommandItem value="Archive" disabled>
                  <ArchiveIcon />
                  Archive
                </CommandItem>
              </CommandGroup>
              <CommandSeparator />
              <CommandGroup heading="Go to">
                <CommandItem value="Profile" onSelect={() => setChosen('Profile')}>
                  <UserIcon />
                  Profile
                </CommandItem>
                <CommandItem value="Settings" onSelect={() => setChosen('Settings')}>
                  <SettingsIcon />
                  Settings
                </CommandItem>
              </CommandGroup>
            </CommandList>
          </Command>
        </div>
        <p className="text-center text-sm text-muted-foreground" aria-live="polite">
          {chosen ? (
            <>
              You chose <span className="font-medium text-foreground">{chosen}</span>.
            </>
          ) : (
            'Nothing chosen yet.'
          )}
        </p>
      </div>
    )
  }

  return null
}
