import type * as React from 'react'
import { Tooltip, TooltipContent, TooltipTrigger, tooltipContentVariants } from '@refraction-ui/react-tooltip'
import { Button } from '@refraction-ui/react-button'
import { TooltipExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Overlays/Tooltip' }
export default meta

/** The tip in place instead of over the page. */
const Tip = ({ children }: { children: React.ReactNode }) => <div className={tooltipContentVariants()}>{children}</div>

/** One word, a line, and more than a line. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start gap-6">
        <Tip>Bold</Tip>
        <Tip>Archive conversation</Tip>
        <Tip>People outside your company can open this link until you turn it off in the sharing settings</Tip>
        <Tip>a-file-name-that-has-no-place-to-break-and-is-wider-than-the-tooltip.pdf</Tip>
      </div>
      <TooltipExamples section="basic" />
    </div>
  ),
}

/** A brand's own tooltip, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-start gap-6"
      style={{
        '--rfr-tooltip-bg': 'hsl(var(--popover))',
        '--rfr-tooltip-fg': 'hsl(var(--popover-foreground))',
        '--rfr-tooltip-border': 'hsl(var(--foreground))',
        '--rfr-tooltip-border-width': '2px',
        '--rfr-tooltip-radius': '0px',
        '--rfr-tooltip-shadow': 'none',
        '--rfr-tooltip-width': '14rem',
        '--rfr-tooltip-padding-x': '1rem',
        '--rfr-tooltip-padding-y': '0.5rem',
        '--rfr-tooltip-font-size': 'var(--font-size-sm,0.875rem)',
        '--rfr-tooltip-font-weight': '600',
      } as React.CSSProperties}
    >
      <Tip>Archive</Tip>
      <Tip>Everyone in the project can read this</Tip>
    </div>
  ),
}

export const Basic = { render: () => <TooltipExamples section="basic" /> }

export const Placements = {
  render: () => (
    <div className="flex flex-wrap items-center justify-center gap-32 px-32 py-20">
      {(['top', 'right', 'bottom', 'left'] as const).map((side) => (
        <Tooltip key={side} placement={side} defaultOpen>
          <TooltipTrigger>
            <Button variant="outline" size="sm" className="capitalize">
              {side}
            </Button>
          </TooltipTrigger>
          <TooltipContent>On the {side}</TooltipContent>
        </Tooltip>
      ))}
    </div>
  ),
}

export const Delay = { render: () => <TooltipExamples section="delay" /> }
