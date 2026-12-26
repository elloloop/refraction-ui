'use client'

import * as React from 'react'
import { Field } from '@refraction-ui/react-field'
import { Input } from '@refraction-ui/react-input'
import { Switch } from '@refraction-ui/react-switch'

/** What the components page shows for Field. */
export default function Preview() {
  const [news, setNews] = React.useState(true)
  return (
    <div className="grid w-60 gap-4">
      <Field label="Work email" hint="For receipts and sign-in links.">
        <Input type="email" placeholder="you@example.com" />
      </Field>
      <Field label="Send me product news" layout="inline">
        <Switch checked={news} onCheckedChange={setNews} />
      </Field>
    </div>
  )
}
