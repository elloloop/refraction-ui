import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuLabel,
  menuContentVariants,
  menuShortcutClass,
} from '@refraction-ui/react-dropdown-menu'
import { Button } from '@refraction-ui/react-button'
import { ArchiveIcon, CardIcon, CopyIcon, LinkIcon, PencilIcon, SettingsIcon, SignOutIcon, TrashIcon, UserIcon } from './icons'
import { DropdownMenuExamples } from './examples'

const meta: Meta<typeof DropdownMenu> = {
  title: 'Overlays/DropdownMenu',
  component: DropdownMenu,
  parameters: {
    layout: 'centered',
  },
  args: {
    defaultOpen: false,
  },
  argTypes: {
    defaultOpen: { control: 'boolean' },
  },
}

export default meta
type Story = StoryObj<typeof meta>

export const Default: Story = {
  render: (args) => (
    <DropdownMenu {...args}>
      <DropdownMenuTrigger asChild>
        <Button variant="outline">Open Menu</Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent>
        <DropdownMenuLabel>My Account</DropdownMenuLabel>
        <DropdownMenuSeparator />
        <DropdownMenuItem onSelect={() => alert('Profile')}>Profile</DropdownMenuItem>
        <DropdownMenuItem onSelect={() => alert('Settings')}>Settings</DropdownMenuItem>
        <DropdownMenuItem onSelect={() => alert('Billing')}>Billing</DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem disabled>Disabled Item</DropdownMenuItem>
        <DropdownMenuItem onSelect={() => alert('Logout')}>Logout</DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  ),
}

/** The rows on the menu's surface, in place instead of over the page. */
function Surface({ className = '', children }: { className?: string; children: React.ReactNode }) {
  return (
    <DropdownMenu>
      <div role="menu" aria-label="Menu" className={`${menuContentVariants()} ${className}`}>
        {children}
      </div>
    </DropdownMenu>
  )
}

const Keys = ({ children }: { children: React.ReactNode }) => <span className={menuShortcutClass}>{children}</span>

/** Every part and state, on open surfaces. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start gap-6">
        <Surface className="w-56">
          <DropdownMenuLabel>My account</DropdownMenuLabel>
          <DropdownMenuItem><UserIcon />Profile<Keys>⇧⌘P</Keys></DropdownMenuItem>
          <DropdownMenuItem data-highlighted=""><CardIcon />Billing<Keys>⌘B</Keys></DropdownMenuItem>
          <DropdownMenuItem><SettingsIcon />Settings<Keys>⌘,</Keys></DropdownMenuItem>
          <DropdownMenuItem disabled><LinkIcon />Invite people</DropdownMenuItem>
          <DropdownMenuSeparator />
          <DropdownMenuItem><SignOutIcon />Log out</DropdownMenuItem>
        </Surface>
        <Surface>
          <DropdownMenuItem>Edit</DropdownMenuItem>
          <DropdownMenuItem data-highlighted="">Duplicate</DropdownMenuItem>
          <DropdownMenuItem disabled>Move</DropdownMenuItem>
        </Surface>
        <Surface className="w-48">
          <DropdownMenuItem variant="destructive"><TrashIcon />Delete</DropdownMenuItem>
          <DropdownMenuItem variant="destructive" data-highlighted=""><TrashIcon />Delete for everybody</DropdownMenuItem>
          <DropdownMenuItem variant="destructive" disabled>Delete all</DropdownMenuItem>
        </Surface>
        <Surface className="w-56">
          <DropdownMenuLabel>A heading that is longer than the menu is wide</DropdownMenuLabel>
          <DropdownMenuItem><CopyIcon />Copy a link that lets anybody in the company read this</DropdownMenuItem>
          <DropdownMenuItem data-highlighted=""><ArchiveIcon /><span className="truncate">Archive the quarterly planning document</span></DropdownMenuItem>
        </Surface>
        <Surface className="h-32 w-48">
          {['January', 'February', 'March', 'April', 'May', 'June', 'July'].map((month) => (
            <DropdownMenuItem key={month}>{month}</DropdownMenuItem>
          ))}
        </Surface>
      </div>
      <DropdownMenuExamples section="basic" />
    </div>
  ),
}

/** A brand's own menu, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-menu-bg': 'hsl(var(--foreground))',
        '--rfr-menu-fg': 'hsl(var(--background))',
        '--rfr-menu-border': 'hsl(var(--foreground))',
        '--rfr-menu-radius': '0px',
        '--rfr-menu-shadow': 'none',
        '--rfr-menu-padding-x': '0px',
        '--rfr-menu-padding-y': '0.5rem',
        '--rfr-menu-item-height': '2.5rem',
        '--rfr-menu-item-padding-x': '1rem',
        '--rfr-menu-item-gap': '0.75rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--background))',
        '--rfr-menu-item-fg-active': 'hsl(var(--foreground))',
        '--rfr-menu-icon-fg': 'hsl(var(--background))',
        '--rfr-menu-label-fg': 'hsl(var(--background))',
        '--rfr-menu-label-font-weight': '700',
        '--rfr-menu-separator-bg': 'hsl(var(--background) / 0.3)',
      } as React.CSSProperties}
    >
      <Surface className="w-56">
        <DropdownMenuLabel>Document</DropdownMenuLabel>
        <DropdownMenuItem><PencilIcon />Rename</DropdownMenuItem>
        <DropdownMenuItem data-highlighted=""><CopyIcon />Duplicate</DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem><ArchiveIcon />Archive</DropdownMenuItem>
      </Surface>
    </div>
  ),
}
