'use client'

import * as React from 'react'
import { SwatchPicker, type SwatchOption } from '@refraction-ui/react-swatch-picker'

interface SwatchPickerExamplesProps {
  section: 'basic' | 'disabled'
}

type Colour = 'neutral' | 'primary' | 'success' | 'warning' | 'destructive'

const COLOURS: SwatchOption<Colour>[] = [
  { value: 'neutral', label: 'Neutral', swatchClassName: 'bg-muted-foreground' },
  { value: 'primary', label: 'Primary', swatchClassName: 'bg-primary' },
  { value: 'success', label: 'Success', swatchClassName: 'bg-success' },
  { value: 'warning', label: 'Warning', swatchClassName: 'bg-warning' },
  { value: 'destructive', label: 'Destructive', swatchClassName: 'bg-destructive' },
]

export function SwatchPickerExamples({ section }: SwatchPickerExamplesProps) {
  const [colour, setColour] = React.useState<Colour>('primary')
  return (
    <div className="rounded-lg border border-border bg-card p-6 space-y-3">
      <SwatchPicker label="Label colour" options={COLOURS} value={colour} onChange={setColour} disabled={section === 'disabled'} />
      <p className="text-sm text-muted-foreground">Chosen: {COLOURS.find((option) => option.value === colour)?.label}</p>
    </div>
  )
}
