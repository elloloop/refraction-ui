import * as React from 'react'
import { Checkbox, type CheckboxProps } from '@refraction-ui/react-checkbox'
import { Field } from '@refraction-ui/react-field'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-4'

function Box({ initial = false, ...props }: CheckboxProps & { initial?: CheckboxProps['checked'] }) {
  const [checked, setChecked] = React.useState(initial)
  return <Checkbox checked={checked} onCheckedChange={setChecked} {...props} />
}

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Box aria-label="Unchecked" />
      <Box aria-label="Checked" initial />
      <Box aria-label="Mixed" initial="indeterminate" />
      <Box aria-label="Invalid" aria-invalid />
      <Box aria-label="Disabled" disabled />
      <Box aria-label="Disabled checked" disabled initial />
      <Box aria-label="Disabled mixed" disabled initial="indeterminate" />
    </div>
  ),
  sizes: () => (
    <div className="flex flex-col gap-4">
      {(['sm', 'default', 'lg'] as const).map((size) => (
        <div key={size} className="flex items-center gap-4">
          <Box size={size} aria-label={`${size} unchecked`} />
          <Box size={size} aria-label={`${size} checked`} initial />
          <Box size={size} aria-label={`${size} mixed`} initial="indeterminate" />
        </div>
      ))}
    </div>
  ),
  labelled: () => (
    <div className={column}>
      <Field label="Send me news" layout="inline">
        <Box />
      </Field>
      <Field label="Keep me signed in" hint="Only on a device of your own." layout="inline">
        <Box initial />
      </Field>
      <Field label="I agree to the terms" error="Agree to the terms to go on." layout="inline">
        <Box />
      </Field>
      <Field label="A label that is much longer than the room there is for it in one line of this column" layout="inline">
        <Box />
      </Field>
      <Field label="Not for you" layout="inline">
        <Box disabled />
      </Field>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Field label="שלחו לי חדשות" layout="inline">
        <Box />
      </Field>
      <Field label="השאירו אותי מחובר" hint="רק במכשיר שלכם." layout="inline">
        <Box initial />
      </Field>
    </div>
  ),
}
export default examples
