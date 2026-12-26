'use client'

import { useState } from 'react'
import { Switch } from '@refraction-ui/react-switch'

interface SwitchExamplesProps {
  section: 'settings' | 'sizes' | 'states'
}

const settings = [
  { id: 'summary', title: 'Weekly summary', description: 'What changed in your projects, every Monday.', on: true },
  { id: 'mentions', title: 'Mentions', description: 'An email when somebody names you in a comment.', on: true },
  { id: 'news', title: 'Product news', description: 'New features, about once a month.', on: false },
  { id: 'security', title: 'Security alerts', description: 'Always sent, so no sign-in goes unnoticed.', on: true, fixed: true },
]

function SettingsExample() {
  const [on, setOn] = useState(() => new Set(settings.filter((setting) => setting.on).map((setting) => setting.id)))

  const set = (id: string, checked: boolean) => {
    setOn((current) => {
      const next = new Set(current)
      if (checked) next.add(id)
      else next.delete(id)
      return next
    })
  }

  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <ul className="mx-auto max-w-md divide-y divide-border">
        {settings.map((setting) => (
          <li key={setting.id} className="flex items-center justify-between gap-6 py-4 first:pt-0 last:pb-0">
            <div>
              <p id={`switch-${setting.id}`} className="text-sm font-medium text-foreground">
                {setting.title}
              </p>
              <p id={`switch-${setting.id}-hint`} className="mt-0.5 text-sm text-muted-foreground">
                {setting.description}
              </p>
            </div>
            <Switch
              aria-labelledby={`switch-${setting.id}`}
              aria-describedby={`switch-${setting.id}-hint`}
              checked={on.has(setting.id)}
              onCheckedChange={(checked) => set(setting.id, checked)}
              disabled={setting.fixed}
            />
          </li>
        ))}
      </ul>
    </div>
  )
}

/** Says its own state, so that the words stay true when it is pressed. */
function OnOff({ start }: { start: boolean }) {
  const [checked, setChecked] = useState(start)
  return (
    <label className="flex items-center gap-2.5 text-sm text-foreground">
      <Switch checked={checked} onCheckedChange={setChecked} />
      {checked ? 'On' : 'Off'}
    </label>
  )
}

export function SwitchExamples({ section }: SwitchExamplesProps) {
  const [checked1, setChecked1] = useState(false)
  const [checked2, setChecked2] = useState(true)
  const [checked3, setChecked3] = useState(false)

  if (section === 'settings') {
    return <SettingsExample />
  }

  if (section === 'sizes') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-wrap items-center gap-x-8 gap-y-4">
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Switch size="sm" checked={checked1} onCheckedChange={setChecked1} />
            Small
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Switch size="default" checked={checked2} onCheckedChange={setChecked2} />
            Default
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Switch size="lg" checked={checked3} onCheckedChange={setChecked3} />
            Large
          </label>
        </div>
      </div>
    )
  }

  if (section === 'states') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-wrap items-center gap-x-8 gap-y-4">
          <OnOff start={false} />
          <OnOff start />
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Switch disabled checked={false} />
            Disabled, off
          </label>
          <label className="flex items-center gap-2.5 text-sm text-foreground">
            <Switch disabled checked={true} />
            Disabled, on
          </label>
        </div>
      </div>
    )
  }

  return null
}
