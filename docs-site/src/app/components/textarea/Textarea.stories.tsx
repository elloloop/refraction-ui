import type * as React from 'react'
import { Textarea } from '@refraction-ui/react-textarea'
import { TextareaExamples } from './examples'

const meta = { title: 'Inputs/Textarea' }
export default meta

const message = 'Thanks for the walkthrough. The new dashboard loads quickly, and the filters now keep their state when I come back to it.'
const unbroken = 'https://example.com/reports/a-very-long-address-that-has-no-place-to-break-0123456789012345678901234567890123456789'

/** Every size in every state. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      {(['sm', 'default', 'lg'] as const).map((size) => (
        <div key={size} className="grid grid-cols-3 gap-4">
          <Textarea size={size} aria-label="Empty" placeholder="What went well?" />
          <Textarea size={size} aria-label="Filled" rows={4} defaultValue={message} />
          <Textarea size={size} aria-label="Unbroken text" rows={4} defaultValue={unbroken} />
          <Textarea size={size} aria-label="Invalid" aria-invalid placeholder="Required" />
          <Textarea size={size} aria-label="Read-only" readOnly defaultValue="Read-only text" />
          <Textarea size={size} aria-label="Read-only and empty" readOnly placeholder="Nothing here yet" />
          <Textarea size={size} aria-label="Disabled" disabled defaultValue="Disabled text" />
          <Textarea size={size} aria-label="Disabled and empty" disabled placeholder="Disabled" />
          <Textarea size={size} aria-label="Fixed size" className="resize-none" placeholder="Cannot be resized" />
        </div>
      ))}
    </div>
  ),
}

/** A brand's own text area, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="w-96"
      style={{
        '--rfr-textarea-bg': 'hsl(var(--muted))',
        '--rfr-textarea-placeholder': 'hsl(var(--foreground))',
        '--rfr-textarea-border': 'transparent',
        '--rfr-textarea-border-hover': 'hsl(var(--foreground))',
        '--rfr-textarea-radius': '1.25rem',
        '--rfr-textarea-padding-x': '1.25rem',
        '--rfr-textarea-padding-y': '1rem',
        '--rfr-textarea-height': '7rem',
        '--rfr-textarea-font-size': '1rem',
        '--rfr-textarea-shadow': 'none',
      } as React.CSSProperties}
    >
      <Textarea aria-label="Message" placeholder="Tell us about your project" />
    </div>
  ),
}

export const Labelled = { render: () => <TextareaExamples section="main" /> }
export const GrowsWithTheText = { render: () => <TextareaExamples section="grow" /> }
export const Sizes = { render: () => <TextareaExamples section="sizes" /> }
export const States = { render: () => <TextareaExamples section="states" /> }
