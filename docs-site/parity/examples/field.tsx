import * as React from 'react'
import { Field } from '@refraction-ui/react-field'
import { Input } from '@refraction-ui/react-input'
import { Textarea } from '@refraction-ui/react-textarea'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { Switch } from '@refraction-ui/react-switch'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col gap-4'

function Check({ start = false, ...props }: { start?: boolean } & Omit<React.ComponentProps<typeof Checkbox>, 'checked'>) {
  const [checked, setChecked] = React.useState(start)
  return <Checkbox {...props} checked={checked} onCheckedChange={(next) => setChecked(next === true)} />
}

function Toggle({ start = false, ...props }: { start?: boolean } & Omit<React.ComponentProps<typeof Switch>, 'checked'>) {
  const [checked, setChecked] = React.useState(start)
  return <Switch {...props} checked={checked} onCheckedChange={setChecked} />
}

const examples: Examples = {
  stacked: () => (
    <div className={column}>
      <Field label="Work email" hint="We only use it to sign you in." required>
        <Input placeholder="ada@example.com" />
      </Field>
      <Field label="Nickname" optional>
        <Input />
      </Field>
      <Field label="Password" error="Use at least 12 characters." hint="Not shown while there is an error.">
        <Input type="password" defaultValue="abc" />
      </Field>
      <Field label="Account" hint="This cannot be changed.">
        <Input disabled defaultValue="Ada Lovelace" />
      </Field>
      <Field label="About you" hint="A few words.">
        <Textarea placeholder="I write programs." />
      </Field>
    </div>
  ),
  beside: () => (
    <div className={column}>
      <Field label="Keep me signed in" layout="inline">
        <Check />
      </Field>
      <Field label="Send me the weekly summary" layout="inline" hint="Every Monday morning.">
        <Check start />
      </Field>
      <Field label="I agree to the terms" layout="inline" required error="Agree to the terms to go on.">
        <Check />
      </Field>
      <Field label="Dark mode" layout="inline">
        <Toggle start />
      </Field>
      <Field label="Email notifications" layout="horizontal" hint="Replies and mentions.">
        <div className="flex justify-end"><Toggle /></div>
      </Field>
      <Field label="Name" layout="horizontal">
        <Input defaultValue="Grace Hopper" />
      </Field>
    </div>
  ),
  eyebrow: () => (
    <div className={column}>
      <Field label="Project" labelTone="eyebrow" hint="Shown in the list.">
        <Input defaultValue="Analytical engine" />
      </Field>
      <Field label="Owner" labelTone="eyebrow" required>
        <Input defaultValue="Ada Lovelace" />
      </Field>
      <Field label="Archived" labelTone="eyebrow" layout="inline">
        <Check />
      </Field>
    </div>
  ),
  long: () => (
    <div className={column}>
      <Field
        label="The name of the person we should write to when nobody else in the team answers"
        hint="They get one message a day at most, and can turn that off at any time from any of those messages."
        required
      >
        <Input />
      </Field>
      <Field label="Billing address" error="The address has to name a street, a town and a post code, so that the invoice can reach you by post.">
        <Input defaultValue="12 Analytical Row" />
      </Field>
      <Field label="Tell everybody in the workspace whenever a document that I own is moved or removed" layout="inline">
        <Check />
      </Field>
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <Field label="Work email" hint="We only use it to sign you in." required>
        <Input placeholder="ada@example.com" />
      </Field>
      <Field label="Keep me signed in" layout="inline" hint="On this device.">
        <Check start />
      </Field>
      <Field label="Email notifications" layout="horizontal">
        <div className="flex justify-end"><Toggle start /></div>
      </Field>
    </div>
  ),
}
export default examples
