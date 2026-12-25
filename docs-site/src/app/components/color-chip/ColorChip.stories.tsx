import type * as React from 'react'
import { ColorChip, COLOR_CHIP_CATEGORIES } from '@refraction-ui/react-color-chip'
import { ColorChipExamples } from './examples'

const meta = { title: 'Data Display/ColorChip' }
export default meta

export const Basic = { render: () => <ColorChipExamples section="basic" /> }
export const WithHint = { render: () => <ColorChipExamples section="hint" /> }
export const Editable = { render: () => <ColorChipExamples section="editable" /> }
export const Palette = { render: () => <ColorChipExamples section="palette" /> }
export const Transcript = { render: () => <ColorChipExamples section="transcript" /> }

/** Every category with a hint and with a pencil, and labels that have no room. */
export const Everything = {
  render: () => (
    <div className="space-y-3">
      {COLOR_CHIP_CATEGORIES.map((category) => (
        <div key={category} className="flex flex-wrap items-center gap-3">
          <ColorChip label={`Category ${category}`} dot={category} />
          <ColorChip label={`Category ${category}`} dot={category} hint="from the calendar" />
          <ColorChip label={`Category ${category}`} dot={category} onEdit={() => {}} />
          <ColorChip label={`Category ${category}`} dot={category} hint="Host" onEdit={() => {}} />
        </div>
      ))}
      <div className="flex w-40 flex-col items-start gap-2">
        <ColorChip label="Somebody with a very long name indeed" dot={3} />
        <ColorChip label="Somebody with a very long name indeed" dot={5} hint="Host" onEdit={() => {}} />
      </div>
    </div>
  ),
}

/** A brand's own chip, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap gap-3"
      style={{
        '--rfr-color-chip-radius': '4px',
        '--rfr-color-chip-padding-x': '0.5rem',
        '--rfr-color-chip-padding-y': '0.25rem',
        '--rfr-color-chip-font-size': '0.8125rem',
        '--rfr-color-chip-font-weight': '600',
        '--rfr-color-chip-border': 'color-mix(in srgb, currentColor 35%, transparent)',
        '--rfr-color-chip-dot-radius': '2px',
        '--rfr-color-chip-dot-size': '0.625rem',
        '--rfr-color-chip-2-bg': 'transparent',
      } as React.CSSProperties}
    >
      <ColorChip label="Design" dot={1} />
      <ColorChip label="Research" dot={2} />
      <ColorChip label="Engineering" dot={4} hint="12 people" />
      <ColorChip label="Support" dot={6} onEdit={() => {}} />
    </div>
  ),
}
