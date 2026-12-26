'use client'

import * as React from 'react'
import { SwatchPicker } from '@refraction-ui/react-swatch-picker'

const colours = [
  { value: 'primary', label: 'Primary', swatchClassName: 'bg-primary' },
  { value: 'success', label: 'Green', swatchClassName: 'bg-success' },
  { value: 'warning', label: 'Amber', swatchClassName: 'bg-warning' },
  { value: 'destructive', label: 'Red', swatchClassName: 'bg-destructive' },
  { value: 'neutral', label: 'Grey', swatchClassName: 'bg-muted-foreground' },
]

/** What the components page shows for Swatch Picker. */
export default function Preview() {
  const [colour, setColour] = React.useState('success')
  return (
    <div className="w-60 space-y-3">
      <p className="text-sm font-medium text-foreground">
        Label colour <span className="font-normal text-muted-foreground">{colours.find((option) => option.value === colour)?.label}</span>
      </p>
      <SwatchPicker label="Label colour" options={colours} value={colour} onChange={setColour} />
    </div>
  )
}
