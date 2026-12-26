'use client'

import type { CSSProperties } from 'react'
import { Textarea } from '@refraction-ui/react-textarea'

interface TextareaExamplesProps {
  section: 'main' | 'sizes' | 'grow' | 'states' | 'branded'
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'
const label = 'block text-sm font-medium text-foreground'
const hint = 'text-xs text-muted-foreground'

const brand = {
  '--rfr-textarea-bg': 'hsl(var(--muted))',
  '--rfr-textarea-border': 'transparent',
  '--rfr-textarea-border-hover': 'hsl(var(--foreground))',
  '--rfr-textarea-radius': '1.25rem',
  '--rfr-textarea-padding-x': '1.25rem',
  '--rfr-textarea-padding-y': '0.875rem',
  '--rfr-textarea-height': '7rem',
  '--rfr-textarea-shadow': 'none',
} as CSSProperties

export function TextareaExamples({ section }: TextareaExamplesProps) {
  if (section === 'main') {
    return (
      <div className={frame}>
        <div className="mx-auto max-w-md space-y-1.5">
          <label htmlFor="textarea-main" className={label}>Release notes</label>
          <Textarea
            id="textarea-main"
            rows={4}
            aria-describedby="textarea-main-hint"
            defaultValue={'Filters now keep their state when you come back to a board.\nExports are twice as fast.'}
          />
          <p id="textarea-main-hint" className={hint}>Shown to everyone in the workspace.</p>
        </div>
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className={frame}>
        <div className="mx-auto flex max-w-md flex-col gap-6">
          <div className="space-y-1.5">
            <label htmlFor="textarea-small" className={label}>Small</label>
            <Textarea id="textarea-small" size="sm" defaultValue="Leave the parcel at the front desk." />
          </div>
          <div className="space-y-1.5">
            <label htmlFor="textarea-default" className={label}>Default</label>
            <Textarea id="textarea-default" defaultValue="Leave the parcel at the front desk." />
          </div>
          <div className="space-y-1.5">
            <label htmlFor="textarea-large" className={label}>Large</label>
            <Textarea id="textarea-large" size="lg" defaultValue="Leave the parcel at the front desk." />
          </div>
        </div>
      </div>
    )
  }

  if (section === 'grow') {
    return (
      <div className={frame}>
        <div className="mx-auto max-w-md space-y-1.5">
          <label htmlFor="textarea-grow" className={label}>Reply</label>
          <Textarea
            id="textarea-grow"
            rows={2}
            maxRows={6}
            className="resize-none"
            aria-describedby="textarea-grow-hint"
            placeholder="Write a reply"
          />
          <p id="textarea-grow-hint" className={hint}>Starts at two rows, grows to six, then scrolls.</p>
        </div>
      </div>
    )
  }

  if (section === 'states') {
    return (
      <div className={frame}>
        <div className="grid gap-6 sm:grid-cols-2">
          <div className="space-y-1.5">
            <label htmlFor="textarea-placeholder" className={label}>Empty</label>
            <Textarea id="textarea-placeholder" placeholder="What went well this week?" />
          </div>
          <div className="space-y-1.5">
            <label htmlFor="textarea-invalid" className={label}>Invalid</label>
            <Textarea
              id="textarea-invalid"
              aria-invalid
              aria-describedby="textarea-invalid-error"
              placeholder="What went well this week?"
            />
            <p id="textarea-invalid-error" className="text-xs text-destructive-text">Write at least one sentence.</p>
          </div>
          <div className="space-y-1.5">
            <label htmlFor="textarea-read-only" className={label}>Read-only</label>
            <Textarea id="textarea-read-only" readOnly defaultValue="Approved by Grace on 14 March." />
          </div>
          <div className="space-y-1.5">
            <label htmlFor="textarea-disabled" className={label}>Disabled</label>
            <Textarea id="textarea-disabled" disabled defaultValue="Comments are closed for this post." />
          </div>
        </div>
      </div>
    )
  }

  if (section === 'branded') {
    return (
      <div className={frame} style={brand}>
        <div className="mx-auto max-w-md space-y-1.5">
          <label htmlFor="textarea-branded" className={label}>Your story</label>
          <Textarea id="textarea-branded" defaultValue="We opened the bakery in spring, with one oven and a borrowed van." />
        </div>
      </div>
    )
  }

  return null
}
