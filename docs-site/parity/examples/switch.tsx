import * as React from 'react'
import { Field } from '@refraction-ui/react-field'
import { Switch, type SwitchProps } from '@refraction-ui/react-switch'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-4'

function Turn({ initial = false, ...props }: SwitchProps & { initial?: boolean }) {
  const [on, setOn] = React.useState(initial)
  return <Switch checked={on} onCheckedChange={setOn} {...props} />
}

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Turn aria-label="Off" />
      <Turn aria-label="On" initial />
      <Turn aria-label="Disabled off" disabled />
      <Turn aria-label="Disabled on" disabled initial />
    </div>
  ),
  sizes: () => (
    <div className="flex flex-col gap-4">
      {(['sm', 'default', 'lg'] as const).map((size) => (
        <div key={size} className="flex items-center gap-4">
          <Turn size={size} aria-label={`${size} off`} />
          <Turn size={size} aria-label={`${size} on`} initial />
        </div>
      ))}
    </div>
  ),
  labelled: () => (
    <div className={column}>
      <Field label="Flight mode" layout="inline">
        <Turn />
      </Field>
      <Field label="Sounds" hint="Plays a tone for a new message." layout="inline">
        <Turn initial />
      </Field>
      <Field label="A label that is much longer than the room there is for it in one line of this column" layout="inline">
        <Turn />
      </Field>
      <Field label="Not for you" layout="inline">
        <Turn disabled />
      </Field>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Field label="מצב טיסה" layout="inline">
        <Turn />
      </Field>
      <Field label="צלילים" layout="inline">
        <Turn initial />
      </Field>
    </div>
  ),
}
export default examples
