'use client'

import * as React from 'react'
import {
  ContextMenu,
  ContextMenuTrigger,
  ContextMenuContent,
  ContextMenuItem,
  ContextMenuCheckboxItem,
  ContextMenuRadioGroup,
  ContextMenuRadioItem,
  ContextMenuLabel,
  ContextMenuSeparator,
  ContextMenuShortcut,
  ContextMenuSub,
  ContextMenuSubTrigger,
  ContextMenuSubContent,
} from '@refraction-ui/react-context-menu'
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
} from '@refraction-ui/react-dropdown-menu'
import { Badge } from '@refraction-ui/react-badge'
import { Button } from '@refraction-ui/react-button'
import { Face, Glyph } from '../cast'

interface ContextMenuExamplesProps {
  section: 'basic' | 'checkable' | 'shared'
}

const frame = 'space-y-4 rounded-lg border border-border bg-card p-6 sm:p-8'
const surface =
  'rounded-lg border border-border bg-background text-sm text-foreground data-[state=open]:bg-muted focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:2px]'

/** Says what to do, then what was done. */
function Result({ value, hint }: { value: string | null; hint: string }) {
  return (
    <p className="text-sm text-muted-foreground" aria-live="polite">
      {value ? `You chose: ${value}` : hint}
    </p>
  )
}

export function ContextMenuExamples({ section }: ContextMenuExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'checkable') return <CheckableExample />
  if (section === 'shared') return <SharedDefinitionExample />
  return null
}

function BasicExample() {
  const [last, setLast] = React.useState<string | null>(null)
  return (
    <div className={frame}>
      <ContextMenu>
        <ContextMenuTrigger asChild>
          <div tabIndex={0} className={`${surface} flex items-start gap-3 p-4`}>
            <Face who="ada" size="md" />
            <div className="min-w-0">
              <p className="flex flex-wrap items-baseline gap-x-2">
                <span className="font-medium">Ada Lovelace</span>
                <span className="text-xs text-muted-foreground">2:14 PM</span>
              </p>
              <p className="mt-0.5">The release goes out at five. Can someone read the notes before then?</p>
            </div>
          </div>
        </ContextMenuTrigger>
        <ContextMenuContent aria-label="Message actions">
          <ContextMenuItem onSelect={() => setLast('Reply')}>
            Reply<ContextMenuShortcut>R</ContextMenuShortcut>
          </ContextMenuItem>
          <ContextMenuItem onSelect={() => setLast('Copy text')}>
            Copy text<ContextMenuShortcut>⌘C</ContextMenuShortcut>
          </ContextMenuItem>
          <ContextMenuItem disabled>Edit (only your own messages)</ContextMenuItem>
          <ContextMenuSub>
            <ContextMenuSubTrigger>Move to</ContextMenuSubTrigger>
            <ContextMenuSubContent aria-label="Destinations">
              <ContextMenuItem onSelect={() => setLast('Move to Archive')}>Archive</ContextMenuItem>
              <ContextMenuItem onSelect={() => setLast('Move to Later')}>Later</ContextMenuItem>
              <ContextMenuSub>
                <ContextMenuSubTrigger>Channel</ContextMenuSubTrigger>
                <ContextMenuSubContent aria-label="Channels">
                  <ContextMenuItem onSelect={() => setLast('Move to #general')}>#general</ContextMenuItem>
                  <ContextMenuItem onSelect={() => setLast('Move to #releases')}>#releases</ContextMenuItem>
                </ContextMenuSubContent>
              </ContextMenuSub>
            </ContextMenuSubContent>
          </ContextMenuSub>
          <ContextMenuSeparator />
          <ContextMenuItem variant="destructive" onSelect={() => setLast('Delete message')}>
            Delete message<ContextMenuShortcut>⌫</ContextMenuShortcut>
          </ContextMenuItem>
        </ContextMenuContent>
      </ContextMenu>
      <Result value={last} hint="Right-click the message, press and hold it, or focus it and press Shift+F10." />
    </div>
  )
}

const channels = [
  { name: 'releases', line: 'Grace: the notes are ready to read', unread: 3 },
  { name: 'general', line: 'Alan: lunch is at one today', unread: 0 },
  { name: 'design', line: 'Katherine: two new drafts for the cover', unread: 5 },
  { name: 'support', line: 'Barbara: answered, thank you', unread: 0 },
]

const orders = {
  newest: () => 0,
  unread: (a, b) => b.unread - a.unread,
  alpha: (a, b) => a.name.localeCompare(b.name, 'en'),
} satisfies Record<string, (a: (typeof channels)[number], b: (typeof channels)[number]) => number>

function CheckableExample() {
  const [showPreviews, setShowPreviews] = React.useState(true)
  const [compact, setCompact] = React.useState(false)
  const [sort, setSort] = React.useState('newest')
  const shown = [...channels].sort(orders[sort as keyof typeof orders])
  return (
    <div className={frame}>
      <ContextMenu>
        <ContextMenuTrigger asChild>
          <div tabIndex={0} role="group" aria-label="Channels" className={`${surface} max-w-md`}>
            <ul className="divide-y divide-border">
              {shown.map(({ name, line, unread }) => (
                <li key={name} className={`flex items-center gap-3 px-4 ${compact ? 'py-1.5' : 'py-3'}`}>
                  <span className="min-w-0 flex-1">
                    <span className={`block truncate ${unread ? 'font-semibold' : ''}`}>{`# ${name}`}</span>
                    {showPreviews && <span className="block truncate text-xs text-muted-foreground">{line}</span>}
                  </span>
                  {unread > 0 && (
                    <Badge className="shrink-0 tabular-nums">
                      {unread}
                      <span className="sr-only"> unread</span>
                    </Badge>
                  )}
                </li>
              ))}
            </ul>
          </div>
        </ContextMenuTrigger>
        <ContextMenuContent aria-label="View options">
          <ContextMenuLabel inset>View</ContextMenuLabel>
          <ContextMenuCheckboxItem checked={showPreviews} onCheckedChange={setShowPreviews}>
            Show message previews
          </ContextMenuCheckboxItem>
          <ContextMenuCheckboxItem checked={compact} onCheckedChange={setCompact}>
            Compact rows
          </ContextMenuCheckboxItem>
          <ContextMenuSeparator />
          <ContextMenuLabel inset id="ctx-sort-label">
            Sort by
          </ContextMenuLabel>
          <ContextMenuRadioGroup value={sort} onValueChange={setSort} aria-labelledby="ctx-sort-label">
            <ContextMenuRadioItem value="newest">Newest first</ContextMenuRadioItem>
            <ContextMenuRadioItem value="unread">Unread first</ContextMenuRadioItem>
            <ContextMenuRadioItem value="alpha">A to Z</ContextMenuRadioItem>
          </ContextMenuRadioGroup>
        </ContextMenuContent>
      </ContextMenu>
      <p className="text-sm text-muted-foreground">Right-click the list to change what it shows, and in which order.</p>
    </div>
  )
}

/** One menu definition, rendered by both a DropdownMenu and a ContextMenu. */
const FILE_ACTIONS = [
  { label: 'Open' },
  { label: 'Rename' },
  { label: 'Share (owners only)', disabled: true },
  { label: 'Download' },
]

const FILES = [
  { name: 'Roadmap.pdf', size: '1.2 MB' },
  { name: 'Budget.xlsx', size: '84 KB' },
]

function SharedDefinitionExample() {
  const [last, setLast] = React.useState<string | null>(null)
  return (
    <div className={frame}>
      <div className="space-y-2">
        {FILES.map((file) => {
          const itemProps = (action: (typeof FILE_ACTIONS)[number]) => ({
            disabled: action.disabled,
            onSelect: () => setLast(`${action.label}, ${file.name}`),
            children: action.label,
          })
          return (
            <ContextMenu key={file.name}>
              <ContextMenuTrigger asChild>
                <div tabIndex={0} role="group" aria-label={file.name} className={`${surface} flex h-12 items-center gap-3 ps-4 pe-2`}>
                  <Glyph name="file" className="size-4 shrink-0 text-muted-foreground" />
                  <span className="min-w-0 flex-1 truncate font-medium">{file.name}</span>
                  <span className="shrink-0 tabular-nums text-muted-foreground">{file.size}</span>
                  <DropdownMenu>
                    <DropdownMenuTrigger asChild>
                      <Button variant="ghost" size="icon-sm" aria-label={`Actions for ${file.name}`}>
                        <Glyph name="more" />
                      </Button>
                    </DropdownMenuTrigger>
                    <DropdownMenuContent align="end" aria-label={`Actions for ${file.name}`}>
                      {FILE_ACTIONS.map((action) => (
                        <DropdownMenuItem key={action.label} {...itemProps(action)} />
                      ))}
                    </DropdownMenuContent>
                  </DropdownMenu>
                </div>
              </ContextMenuTrigger>
              <ContextMenuContent aria-label={`Actions for ${file.name}`}>
                {FILE_ACTIONS.map((action) => (
                  <ContextMenuItem key={action.label} {...itemProps(action)} />
                ))}
              </ContextMenuContent>
            </ContextMenu>
          )
        })}
      </div>
      <Result value={last} hint="Right-click a file, or press the button at its end." />
    </div>
  )
}
