'use client'

import * as React from 'react'
import { Checkbox } from '@refraction-ui/react-checkbox'

const topics = ['Comments', 'Mentions', 'Weekly summary'] as const

/** What the components page shows for Checkbox. */
export default function Preview() {
  const [chosen, setChosen] = React.useState<string[]>(['Comments', 'Mentions'])
  const all = chosen.length === topics.length
  return (
    <div className="w-60 space-y-3 text-sm text-foreground">
      <label className="flex items-center gap-2.5 font-medium">
        <Checkbox
          checked={all || (chosen.length > 0 && 'indeterminate')}
          onCheckedChange={() => setChosen(all ? [] : [...topics])}
        />
        Email me about
      </label>
      {topics.map((topic) => (
        <label key={topic} className="ml-[1.625rem] flex items-center gap-2.5">
          <Checkbox
            checked={chosen.includes(topic)}
            onCheckedChange={(on) => setChosen(on ? [...chosen, topic] : chosen.filter((other) => other !== topic))}
          />
          {topic}
        </label>
      ))}
    </div>
  )
}
