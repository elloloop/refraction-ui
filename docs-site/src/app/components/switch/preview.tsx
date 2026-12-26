'use client'

import * as React from 'react'
import { Switch } from '@refraction-ui/react-switch'

function Setting({ name, on = false }: { name: string; on?: boolean }) {
  const [checked, setChecked] = React.useState(on)
  return (
    <label className="flex items-center justify-between gap-4">
      {name}
      <Switch checked={checked} onCheckedChange={setChecked} />
    </label>
  )
}

/** What the components page shows for Switch. */
export default function Preview() {
  return (
    <div className="w-60 space-y-4 text-sm font-medium text-foreground">
      <Setting name="Automatic updates" on />
      <Setting name="Share usage data" />
      <Setting name="Dark at night" on />
    </div>
  )
}
