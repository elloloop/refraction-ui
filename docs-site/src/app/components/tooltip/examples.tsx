'use client'

import type * as React from 'react'
import { Tooltip, TooltipTrigger, TooltipContent, tooltipContentVariants } from '@refraction-ui/react-tooltip'
import { Button } from '@refraction-ui/react-button'
import { Glyph, type GlyphName } from '../cast'

interface TooltipExamplesProps {
  section: 'basic' | 'sides' | 'delay' | 'branded'
}

const actions: { label: string; tip: string; icon: GlyphName }[] = [
  { label: 'Star', tip: 'Keep at the top', icon: 'star' },
  { label: 'Move', tip: 'Move to a folder', icon: 'folder' },
  { label: 'Remind me', tip: 'Remind me on Monday', icon: 'bell' },
  { label: 'Delete', tip: 'Delete, and keep a copy for 30 days', icon: 'trash' },
]

const brand = {
  '--rfr-tooltip-bg': 'hsl(var(--popover))',
  '--rfr-tooltip-fg': 'hsl(var(--popover-foreground))',
  '--rfr-tooltip-border': 'hsl(var(--foreground))',
  '--rfr-tooltip-border-width': '2px',
  '--rfr-tooltip-radius': '0',
  '--rfr-tooltip-font-weight': 600,
} as React.CSSProperties

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'

export function TooltipExamples({ section }: TooltipExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={`${frame} flex justify-center`}>
        <div className="flex gap-1 rounded-[var(--card-radius,var(--radius))] border border-border bg-background p-1.5">
          {actions.map(({ label, tip, icon }) => (
            <Tooltip key={label}>
              <TooltipTrigger>
                <Button variant="ghost" size="icon" aria-label={label}>
                  <Glyph name={icon} className="size-5" />
                </Button>
              </TooltipTrigger>
              <TooltipContent>{tip}</TooltipContent>
            </Tooltip>
          ))}
        </div>
      </div>
    )
  }

  if (section === 'sides') {
    return (
      <div className={`${frame} flex flex-wrap justify-center gap-3`}>
        {(['top', 'right', 'bottom', 'left'] as const).map((side) => (
          <Tooltip key={side} placement={side}>
            <TooltipTrigger>
              <Button variant="outline" className="capitalize">
                {side}
              </Button>
            </TooltipTrigger>
            <TooltipContent>On the {side}</TooltipContent>
          </Tooltip>
        ))}
      </div>
    )
  }

  if (section === 'delay') {
    return (
      <div className={`${frame} flex flex-wrap justify-center gap-3`}>
        <Tooltip delayDuration={0}>
          <TooltipTrigger>
            <Button variant="outline">No delay</Button>
          </TooltipTrigger>
          <TooltipContent>Shown at once</TooltipContent>
        </Tooltip>
        <Tooltip delayDuration={700}>
          <TooltipTrigger>
            <Button variant="outline">Long delay</Button>
          </TooltipTrigger>
          <TooltipContent>Shown after 700 ms</TooltipContent>
        </Tooltip>
      </div>
    )
  }

  if (section === 'branded') {
    return (
      // Drawn in place instead of over the page, to be seen without a pointer.
      <div className={`${frame} flex flex-wrap items-center justify-center gap-4`}>
        <div className={tooltipContentVariants()}>Remind me on Monday</div>
        <div className={tooltipContentVariants()} style={brand}>
          Remind me on Monday
        </div>
      </div>
    )
  }

  return null
}
