import type * as React from 'react'
import { SwatchPicker } from '@refraction-ui/react-swatch-picker'
import { SwatchPickerExamples } from './examples'

const meta = { title: 'Inputs/SwatchPicker' }
export default meta

export const Basic = { render: () => <SwatchPickerExamples section="basic" /> }
export const Disabled = { render: () => <SwatchPickerExamples section="disabled" /> }

const colours = [
  { value: 'page', label: 'Page', swatchClassName: 'bg-background' },
  { value: 'muted', label: 'Muted', swatchClassName: 'bg-muted' },
  { value: 'text', label: 'Text', swatchClassName: 'bg-foreground' },
  { value: 'primary', label: 'Primary', swatchClassName: 'bg-primary' },
  { value: 'success', label: 'Success', swatchClassName: 'bg-success' },
  { value: 'warning', label: 'Warning', swatchClassName: 'bg-warning' },
  { value: 'destructive', label: 'Destructive', swatchClassName: 'bg-destructive' },
  { value: 'own', label: 'A colour of its own', color: '#0d9488' },
]

/** Each colour chosen in turn, those of the page and its text too, and disabled. */
export const Everything = {
  render: () => (
    <div className="space-y-5">
      {colours.map((colour) => (
        <SwatchPicker key={colour.value} label={`${colour.label} chosen`} options={colours} value={colour.value} onChange={() => {}} />
      ))}
      <SwatchPicker label="Disabled" options={colours} value="primary" onChange={() => {}} disabled />
      <div className="w-32">
        <SwatchPicker label="In a narrow place" options={colours} value="success" onChange={() => {}} />
      </div>
    </div>
  ),
}

/** A brand's own swatches, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-swatch-picker-size': '2.5rem',
        '--rfr-swatch-picker-radius': '0.5rem',
        '--rfr-swatch-picker-gap': '1rem',
        '--rfr-swatch-picker-border-checked': 'hsl(var(--primary))',
      } as React.CSSProperties}
    >
      <SwatchPicker label="Accent" options={colours} value="success" onChange={() => {}} />
    </div>
  ),
}
