'use client'

import * as React from 'react'
import { SwatchPicker, type SwatchOption } from '@refraction-ui/react-swatch-picker'

interface SwatchPickerExamplesProps {
  section: 'basic' | 'disabled'
}

type Colour = 'grey' | 'violet' | 'blue' | 'green' | 'amber' | 'pink'

const COLOURS: SwatchOption<Colour>[] = [
  { value: 'grey', label: 'Grey', swatchClassName: 'bg-muted-foreground' },
  { value: 'violet', label: 'Violet', swatchClassName: 'bg-category-1' },
  { value: 'blue', label: 'Blue', swatchClassName: 'bg-category-5' },
  { value: 'green', label: 'Green', swatchClassName: 'bg-category-6' },
  { value: 'amber', label: 'Amber', swatchClassName: 'bg-category-3' },
  { value: 'pink', label: 'Pink', swatchClassName: 'bg-category-4' },
]

export function SwatchPickerExamples({ section }: SwatchPickerExamplesProps) {
  const [colour, setColour] = React.useState<Colour>('blue')
  return (
    <div className="rounded-xl border border-border bg-card p-8 space-y-3">
      <p className="text-sm font-medium text-foreground">
        Label colour{' '}
        <span className="font-normal text-muted-foreground">{COLOURS.find((option) => option.value === colour)?.label}</span>
      </p>
      <SwatchPicker label="Label colour" options={COLOURS} value={colour} onChange={setColour} disabled={section === 'disabled'} />
    </div>
  )
}
