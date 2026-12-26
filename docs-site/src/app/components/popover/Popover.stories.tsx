import type * as React from 'react'
import {
  Popover,
  PopoverTrigger,
  PopoverContent,
  popoverContentVariants,
} from '@refraction-ui/react-popover'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import { PopoverExamples } from './examples'
import { ShareContent } from './share'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Overlays/Popover' }
export default meta

/** The surface in place instead of over the page. */
function Surface({ className = '', children }: { className?: string; children: React.ReactNode }) {
  return <div className={`${popoverContentVariants()} ${className}`}>{children}</div>
}

/** The surface with its default size, another size, and more than it is wide. */
export const Everything = {
  render: () => (
      <div className="flex flex-wrap items-start gap-6">
        <Surface>
          <ShareContent action={<Button variant="ghost" size="sm">Close</Button>} />
        </Surface>
        <Surface className="w-44 p-3">
          <p className="text-sm text-muted-foreground">Narrower, with less room around the text.</p>
        </Surface>
        <Surface>
          <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-sm">
            <dt className="text-muted-foreground">Owner</dt>
            <dd className="text-right font-medium">Ada Lovelace</dd>
            <dt className="text-muted-foreground">Folder</dt>
            <dd className="break-words text-right font-medium">Planning, budgets and quarterly reviews</dd>
          </dl>
        </Surface>
      </div>
  ),
}

/** A brand's own popover, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-popover-bg': 'hsl(var(--foreground))',
        '--rfr-popover-fg': 'hsl(var(--background))',
        '--rfr-popover-border': 'hsl(var(--foreground))',
        '--rfr-popover-radius': '0px',
        '--rfr-popover-shadow': '0.5rem 0.5rem 0 hsl(var(--border))',
        '--rfr-popover-width': '15rem',
        '--rfr-popover-padding-x': '1.5rem',
        '--rfr-popover-padding-y': '1.25rem',
      } as React.CSSProperties}
    >
      <Surface>
        <p className="text-sm font-semibold">Saved</p>
        <p className="text-sm">Everyone in the project sees the new version.</p>
      </Surface>
    </div>
  ),
}

export const Basic = { render: () => <PopoverExamples section="basic" /> }

/** Beside its trigger, and on a phone a sheet at the bottom. */
export const SheetOnPhone = { render: () => <PopoverExamples section="sheet" /> }

export const Placements = {
  render: () => (
    // One row, with room on each side for the one that opens there.
    <div className="flex w-fit gap-x-16 pb-28 pl-48 pr-48 pt-20">
      {(['left', 'top', 'bottom', 'right'] as const).map((side) => (
        <Popover key={side} placement={side} defaultOpen>
          <PopoverTrigger className={`${buttonVariants({ variant: 'secondary', size: 'sm' })} capitalize`}>
            {side}
          </PopoverTrigger>
          <PopoverContent className="w-44 p-3">
            <p className="text-sm text-muted-foreground">
              This popover is placed on the {side}.
            </p>
          </PopoverContent>
        </Popover>
      ))}
    </div>
  ),
}
