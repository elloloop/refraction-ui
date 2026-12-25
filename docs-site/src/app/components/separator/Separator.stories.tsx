import type * as React from 'react'
import { Separator } from '@refraction-ui/react-separator'
import { SeparatorExamples } from './examples'

const meta = { title: 'Layout/Separator' }
export default meta

export const Basic = { render: () => <SeparatorExamples section="basic" /> }
export const Labeled = {
  render: () => <SeparatorExamples section="labeled" />,
}
export const Vertical = {
  render: () => <SeparatorExamples section="vertical" />,
}
export const Subtle = {
  render: () => <SeparatorExamples section="subtle" />,
}

/** Both ways and both tones, with and without a label, and a label with little room. */
export const Everything = {
  render: () => (
    <div className="max-w-md space-y-6 text-sm">
      {(['default', 'subtle'] as const).map((tone) => (
        <div key={tone} className="space-y-6">
          <Separator tone={tone} />
          <Separator tone={tone} label="or" />
          <Separator tone={tone} label="Continue with another account" decorative={false} />
          <div className="flex items-center gap-4">
            <span>Edit</span>
            <Separator tone={tone} orientation="vertical" />
            <span>Share</span>
            <Separator tone={tone} orientation="vertical" className="h-6" />
            <span>Delete</span>
          </div>
        </div>
      ))}
      <div className="w-32">
        <Separator label="Earlier this week" />
      </div>
    </div>
  ),
}

/** A brand's own rule, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-md space-y-6 text-sm"
      style={{
        '--rfr-separator-bg': 'hsl(var(--foreground))',
        '--rfr-separator-size': '2px',
        '--rfr-separator-label-fg': 'hsl(var(--foreground))',
        '--rfr-separator-label-font-size': '0.875rem',
        '--rfr-separator-label-font-weight': '700',
        '--rfr-separator-label-padding-x': '1rem',
      } as React.CSSProperties}
    >
      <Separator />
      <Separator label="Chapter two" />
      <div className="flex items-center gap-4">
        <span>Before</span>
        <Separator orientation="vertical" />
        <span>After</span>
      </div>
    </div>
  ),
}
