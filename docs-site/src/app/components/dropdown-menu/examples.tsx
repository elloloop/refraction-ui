'use client'

import * as React from 'react'
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuLabel,
  menuShortcutClass,
} from '@refraction-ui/react-dropdown-menu'
import { Button } from '@refraction-ui/react-button'
import { Face, Glyph } from '../cast'
import {
  ArchiveIcon,
  CardIcon,
  ChevronDownIcon,
  CopyIcon,
  LinkIcon,
  PencilIcon,
  SettingsIcon,
  SignOutIcon,
  TrashIcon,
  UserIcon,
} from './icons'

interface DropdownMenuExamplesProps {
  section: 'basic'
}

const Keys = ({ children }: { children: React.ReactNode }) => <span className={menuShortcutClass}>{children}</span>

export function DropdownMenuExamples({ section }: DropdownMenuExamplesProps) {
  const [chosen, setChosen] = React.useState<string | null>(null)
  if (section !== 'basic') return null
  return (
    <div className="space-y-6 rounded-lg border border-border bg-card p-6 sm:p-8">
      <div className="flex flex-wrap items-center gap-4">
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <Button variant="outline">
              <Face who="ada" />
              Ada Lovelace
              <ChevronDownIcon className="size-4 text-muted-foreground" />
            </Button>
          </DropdownMenuTrigger>
          <DropdownMenuContent aria-label="Account" className="w-56">
            <DropdownMenuLabel>My account</DropdownMenuLabel>
            <DropdownMenuItem onSelect={() => setChosen('Profile')}><UserIcon />Profile<Keys>⇧⌘P</Keys></DropdownMenuItem>
            <DropdownMenuItem onSelect={() => setChosen('Settings')}><SettingsIcon />Settings<Keys>⌘,</Keys></DropdownMenuItem>
            <DropdownMenuItem disabled><CardIcon />Billing (owners only)</DropdownMenuItem>
            <DropdownMenuSeparator />
            <DropdownMenuItem onSelect={() => setChosen('Log out')}><SignOutIcon />Log out</DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>

        <div className="flex h-14 min-w-64 flex-1 items-center gap-3 rounded-lg border border-border bg-background ps-4 pe-2 text-sm">
          <Glyph name="file" className="size-4 shrink-0 text-muted-foreground" />
          <span className="min-w-0 flex-1 truncate font-medium text-foreground">Plan for the spring</span>
          <DropdownMenu>
            <DropdownMenuTrigger asChild>
              <Button variant="ghost" size="icon" aria-label="Actions for Plan for the spring">
                <Glyph name="more" className="size-4" />
              </Button>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end" aria-label="Document" className="w-48">
              <DropdownMenuItem onSelect={() => setChosen('Rename')}><PencilIcon />Rename<Keys>F2</Keys></DropdownMenuItem>
              <DropdownMenuItem onSelect={() => setChosen('Duplicate')}><CopyIcon />Duplicate<Keys>⌘D</Keys></DropdownMenuItem>
              <DropdownMenuItem onSelect={() => setChosen('Copy link')}><LinkIcon />Copy link</DropdownMenuItem>
              <DropdownMenuSeparator />
              <DropdownMenuItem onSelect={() => setChosen('Archive')}><ArchiveIcon />Archive</DropdownMenuItem>
              <DropdownMenuItem variant="destructive" onSelect={() => setChosen('Delete')}><TrashIcon />Delete</DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </div>
      </div>
      <p className="text-sm text-muted-foreground" aria-live="polite">
        {chosen ? `You chose ${chosen}.` : 'Open a menu and choose something.'}
      </p>
    </div>
  )
}
