import type * as React from 'react'
import {
  ContextMenu,
  ContextMenuCheckboxItem,
  ContextMenuItem,
  ContextMenuLabel,
  ContextMenuRadioGroup,
  ContextMenuRadioItem,
  ContextMenuSeparator,
  ContextMenuShortcut,
  ContextMenuSub,
  ContextMenuSubTrigger,
  contextMenuContentVariants,
} from '@refraction-ui/react-context-menu'
import { CopyIcon, LinkIcon, PencilIcon, TrashIcon } from '../dropdown-menu/icons'
import { ContextMenuExamples } from './examples'

// Curated from the docs-site examples (real adapter, real props).
const meta = { title: 'Overlays/ContextMenu' }
export default meta

/** The rows on the menu's surface, in place instead of at the pointer. */
function Surface({ className = '', children }: { className?: string; children: React.ReactNode }) {
  return (
    <ContextMenu>
      <div role="menu" aria-label="Menu" className={`${contextMenuContentVariants()} ${className}`}>
        {children}
      </div>
    </ContextMenu>
  )
}

/** Every part and state, on open surfaces. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start gap-6">
        <Surface className="w-60">
          <ContextMenuItem><PencilIcon />Rename<ContextMenuShortcut>F2</ContextMenuShortcut></ContextMenuItem>
          <ContextMenuItem data-highlighted=""><CopyIcon />Copy text<ContextMenuShortcut>⌘C</ContextMenuShortcut></ContextMenuItem>
          <ContextMenuItem disabled><LinkIcon />Copy link</ContextMenuItem>
          <ContextMenuSub><ContextMenuSubTrigger inset>Move to</ContextMenuSubTrigger></ContextMenuSub>
          <ContextMenuSeparator />
          <ContextMenuItem variant="destructive"><TrashIcon />Delete<ContextMenuShortcut>⌫</ContextMenuShortcut></ContextMenuItem>
        </Surface>
        <Surface className="w-60">
          <ContextMenuLabel inset>View</ContextMenuLabel>
          <ContextMenuCheckboxItem checked>Show message previews</ContextMenuCheckboxItem>
          <ContextMenuCheckboxItem checked data-highlighted="">Compact rows</ContextMenuCheckboxItem>
          <ContextMenuCheckboxItem>Unread first</ContextMenuCheckboxItem>
          <ContextMenuSeparator />
          <ContextMenuLabel inset>Sort by</ContextMenuLabel>
          <ContextMenuRadioGroup value="newest" aria-label="Sort by">
            <ContextMenuRadioItem value="newest">Newest first</ContextMenuRadioItem>
            <ContextMenuRadioItem value="alpha" disabled>A to Z</ContextMenuRadioItem>
          </ContextMenuRadioGroup>
        </Surface>
        <Surface>
          <ContextMenuItem variant="destructive">Remove</ContextMenuItem>
          <ContextMenuItem variant="destructive" data-highlighted=""><TrashIcon />Delete</ContextMenuItem>
          <ContextMenuItem variant="destructive" disabled>Delete all</ContextMenuItem>
        </Surface>
      </div>
      <ContextMenuExamples section="basic" />
      <ContextMenuExamples section="shared" />
    </div>
  ),
}

/** A brand's own menu, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-menu-border': 'hsl(var(--foreground))',
        '--rfr-menu-border-width': '2px',
        '--rfr-menu-radius': '1.25rem',
        '--rfr-menu-shadow': 'none',
        '--rfr-menu-padding-x': '0.5rem',
        '--rfr-menu-padding-y': '0.5rem',
        '--rfr-menu-item-height': '2.25rem',
        '--rfr-menu-item-padding-x': '0.75rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--foreground))',
        '--rfr-menu-item-fg-active': 'hsl(var(--background))',
        '--rfr-menu-separator-bg': 'hsl(var(--foreground))',
        '--rfr-context-menu-destructive-fg': 'hsl(var(--foreground))',
        '--rfr-context-menu-indicator-fg': 'hsl(var(--primary))',
      } as React.CSSProperties}
    >
      <Surface className="w-60">
        <ContextMenuItem inset data-highlighted="">Open</ContextMenuItem>
        <ContextMenuCheckboxItem checked>Pinned</ContextMenuCheckboxItem>
        <ContextMenuSeparator />
        <ContextMenuItem variant="destructive"><TrashIcon />Delete</ContextMenuItem>
      </Surface>
    </div>
  ),
}

export const Basic = { render: () => <ContextMenuExamples section="basic" /> }
export const CheckboxAndRadio = {
  render: () => <ContextMenuExamples section="checkable" />,
}
export const SharedWithDropdownMenu = {
  render: () => <ContextMenuExamples section="shared" />,
}
