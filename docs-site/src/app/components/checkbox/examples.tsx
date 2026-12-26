'use client'

import { useState } from 'react'
import { Checkbox } from '@refraction-ui/react-checkbox'
import type { CheckedState } from '@refraction-ui/react-checkbox'

interface CheckboxExamplesProps {
  section: 'states' | 'group' | 'sizes'
}

const topics = [
  { name: 'Comments', text: 'Someone answers on a page you follow.' },
  { name: 'Mentions', text: 'Someone writes your name.' },
  { name: 'Weekly summary', text: 'Every Monday, what changed in your projects.' },
]

/** One box over the others, which is mixed while some of them are ticked. */
function Group() {
  const [chosen, setChosen] = useState<string[]>(['Comments', 'Mentions'])
  const all = chosen.length === topics.length
  return (
    <div className="rounded-xl border border-border bg-card p-8 text-sm text-foreground">
      <label className="flex w-fit items-center gap-2.5 font-medium">
        <Checkbox
          checked={all || (chosen.length > 0 && 'indeterminate')}
          onCheckedChange={() => setChosen(all ? [] : topics.map((topic) => topic.name))}
        />
        Email me about
      </label>
      <div className="ms-[1.625rem] mt-4 grid gap-4">
        {topics.map(({ name, text }) => (
          <label key={name} className="flex w-fit items-start gap-2.5">
            <Checkbox
              className="mt-0.5"
              checked={chosen.includes(name)}
              onCheckedChange={(on) => setChosen(on ? [...chosen, name] : chosen.filter((other) => other !== name))}
            />
            <span>
              {name}
              <span className="block text-muted-foreground">{text}</span>
            </span>
          </label>
        ))}
      </div>
    </div>
  )
}

export function CheckboxExamples({ section }: CheckboxExamplesProps) {
  const [checked1, setChecked1] = useState<CheckedState>(false)
  const [checked2, setChecked2] = useState<CheckedState>(true)
  const [checked3, setChecked3] = useState<CheckedState>('indeterminate')
  const [checked4, setChecked4] = useState<CheckedState>(false)

  if (section === 'group') return <Group />

  if (section === 'states') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-wrap items-center gap-x-8 gap-y-4">
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Checkbox checked={checked1} onCheckedChange={setChecked1} />
            Unchecked
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Checkbox checked={checked2} onCheckedChange={setChecked2} />
            Checked
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Checkbox checked={checked3} onCheckedChange={setChecked3} />
            Indeterminate
          </label>
          <label className="flex items-center gap-2.5 text-sm text-muted-foreground">
            <Checkbox disabled checked={false} />
            Disabled
          </label>
          <label className="flex items-center gap-2.5 text-sm text-muted-foreground">
            <Checkbox disabled checked={true} />
            Disabled, checked
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Checkbox aria-invalid checked={checked4} onCheckedChange={setChecked4} />
            Invalid
          </label>
        </div>
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-wrap items-center gap-x-8 gap-y-4">
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Checkbox size="sm" checked={true} onCheckedChange={() => {}} />
            Small
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Checkbox size="default" checked={true} onCheckedChange={() => {}} />
            Default
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Checkbox size="lg" checked={true} onCheckedChange={() => {}} />
            Large
          </label>
        </div>
      </div>
    )
  }

  return null
}
