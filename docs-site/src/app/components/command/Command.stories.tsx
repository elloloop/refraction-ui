import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Command,
  CommandInput,
  CommandList,
  CommandEmpty,
  CommandGroup,
  CommandItem,
  CommandSeparator,
} from '@refraction-ui/react-command'
import { menuShortcutClass } from '@refraction-ui/react-dropdown-menu'
import { ArchiveIcon, CopyIcon, LinkIcon, PencilIcon, SettingsIcon, UserIcon } from '../dropdown-menu/icons'
import { CommandExamples } from './examples'
import { paletteClass } from './palette'

const meta: Meta<typeof Command> = {
  title: 'Navigation/Command',
  component: Command,
  argTypes: {},
}

export default meta

type Story = StoryObj<typeof Command>

export const Default: Story = {
  render: (args) => (
    <div className="max-w-md">
      <Command className={paletteClass} {...args}>
        <CommandInput placeholder="Type a command or search…" aria-label="Command" />
        <CommandList>
          <CommandEmpty>No results found.</CommandEmpty>
          <CommandGroup heading="Suggestions">
            <CommandItem>Calendar</CommandItem>
            <CommandItem>Search</CommandItem>
            <CommandItem>Settings</CommandItem>
          </CommandGroup>
          <CommandSeparator />
          <CommandGroup heading="Actions">
            <CommandItem>New File</CommandItem>
            <CommandItem>New Folder</CommandItem>
            <CommandItem disabled>Disabled Action</CommandItem>
          </CommandGroup>
        </CommandList>
      </Command>
    </div>
  ),
}

const Keys = ({ children }: { children: React.ReactNode }) => <span className={menuShortcutClass}>{children}</span>

const DocumentRows = () => (
  <>
    <CommandItem value="rename"><PencilIcon />Rename<Keys>⌘R</Keys></CommandItem>
    <CommandItem value="duplicate"><CopyIcon />Duplicate<Keys>⌘D</Keys></CommandItem>
    <CommandItem value="link" disabled><LinkIcon />Copy link</CommandItem>
  </>
)

/** Every part and state: full, scrolling, long text, rows without a group, nothing found, and filling a panel. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start gap-6">
        <Command className={`${paletteClass} h-auto w-72`}>
          <CommandInput placeholder="Type a command…" aria-label="Command" />
          <CommandList>
            <CommandGroup heading="Document"><DocumentRows /></CommandGroup>
            <CommandSeparator />
            <CommandGroup heading="Go to">
              <CommandItem value="profile"><UserIcon />Profile</CommandItem>
              <CommandItem value="settings"><SettingsIcon />Settings</CommandItem>
            </CommandGroup>
          </CommandList>
        </Command>
        <Command className={`${paletteClass} h-auto w-72`}>
          <CommandInput placeholder="A placeholder that is longer than the field is wide" aria-label="Long text" />
          <CommandList className="max-h-48">
            <CommandGroup heading="A heading that is longer than the palette is wide">
              <CommandItem value="long"><ArchiveIcon />Archive every document nobody has opened since last spring</CommandItem>
              <CommandItem value="cut"><CopyIcon /><span className="truncate">Duplicate the quarterly planning document</span></CommandItem>
              {['January', 'February', 'March', 'April', 'May'].map((month) => <CommandItem key={month}>{month}</CommandItem>)}
            </CommandGroup>
          </CommandList>
        </Command>
        <Command className={`${paletteClass} h-auto w-72`}>
          <CommandInput value="invoice" onChange={() => {}} aria-label="Nothing found" />
          <CommandList><CommandEmpty>No results found.</CommandEmpty></CommandList>
        </Command>
        <Command className={`${paletteClass} h-auto w-72`}>
          <CommandInput placeholder="Not available" disabled aria-label="Disabled" />
          <CommandList>
            <CommandItem>Without a group</CommandItem>
            <CommandItem>Another one</CommandItem>
            <CommandSeparator />
            <CommandItem>After a line</CommandItem>
          </CommandList>
        </Command>
        <div className="w-72 overflow-hidden rounded-lg border border-border">
          <Command>
            <CommandInput placeholder="Fills a panel" aria-label="In a panel" />
            <CommandList><CommandGroup><DocumentRows /></CommandGroup></CommandList>
          </Command>
        </div>
      </div>
      <CommandExamples section="basic" />
    </div>
  ),
}

/** A brand's own palette, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <Command className="[--rfr-command-border-width:2px] [--rfr-command-empty-fg:hsl(var(--foreground))] [--rfr-command-field-font-size:1.125rem] [--rfr-command-field-height:3.5rem] [--rfr-command-field-placeholder:hsl(var(--foreground)/0.7)] [--rfr-command-list-height:16rem] [--rfr-command-shadow:0.375rem_0.375rem_0_hsl(var(--foreground))] [--rfr-menu-bg:hsl(var(--background))] [--rfr-menu-border:hsl(var(--foreground))] [--rfr-menu-fg:hsl(var(--foreground))] [--rfr-menu-icon-fg:hsl(var(--foreground))] [--rfr-menu-item-bg-active:hsl(var(--foreground))] [--rfr-menu-item-fg-active:hsl(var(--background))] [--rfr-menu-item-gap:0.75rem] [--rfr-menu-item-height:2.75rem] [--rfr-menu-item-padding-x:1rem] [--rfr-menu-label-fg:hsl(var(--foreground))] [--rfr-menu-label-font-weight:700] [--rfr-menu-padding-x:0px] [--rfr-menu-padding-y:0px] [--rfr-menu-radius:0px] [--rfr-menu-separator-bg:hsl(var(--foreground))] h-auto w-80">
      <CommandInput placeholder="Find an action" aria-label="Action" />
      <CommandList>
        <CommandGroup heading="Document">
          <CommandItem value="rename"><PencilIcon />Rename</CommandItem>
          <CommandItem value="duplicate"><CopyIcon />Duplicate</CommandItem>
        </CommandGroup>
        <CommandSeparator />
        <CommandGroup><CommandItem value="settings"><SettingsIcon />Settings</CommandItem></CommandGroup>
      </CommandList>
    </Command>
  ),
}
