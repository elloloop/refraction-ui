'use client'

import * as React from 'react'
import { Slider } from '@refraction-ui/react-slider'

function Setting({ name, start }: { name: string; start: number }) {
  const [value, setValue] = React.useState(start)
  return (
    <div className="space-y-2">
      <div className="flex justify-between text-sm">
        <span className="font-medium text-foreground">{name}</span>
        <span className="tabular-nums text-muted-foreground">{value}%</span>
      </div>
      <Slider aria-label={name} value={value} onValueChange={setValue} />
    </div>
  )
}

/** What the components page shows for Slider. */
export default function Preview() {
  return (
    <div className="w-60 space-y-5">
      <Setting name="Volume" start={70} />
      <Setting name="Brightness" start={35} />
    </div>
  )
}
