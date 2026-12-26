import type * as React from 'react'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { Field } from '@refraction-ui/react-field'
import { Input } from '@refraction-ui/react-input'
import { NativeSelect } from '@refraction-ui/react-native-select'
import { Switch } from '@refraction-ui/react-switch'
import { Textarea } from '@refraction-ui/react-textarea'
import { FieldExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/Field' }
export default meta

const longText = 'Send me a message when someone answers, mentions me or shares something with me'

/** Every layout and tone around every kind of control, with short and long words. */
export const Everything = {
  render: () => (
    <div className="grid grid-cols-3 items-start gap-6">
      <Field label="Email">
        <Input placeholder="you@example.com" />
      </Field>
      <Field label="Email" hint="We only use it to send sign-in links.">
        <Input placeholder="you@example.com" />
      </Field>
      <Field label="Email" required hint="We only use it to send sign-in links." error="Enter an address with an @ in it.">
        <Input defaultValue="ada.example.com" />
      </Field>
      <Field label="Phone" optional hint="With the country code.">
        <Input type="tel" />
      </Field>
      <Field label={longText} required error={longText}>
        <Textarea rows={2} />
      </Field>
      <Field label={longText} hint={longText}>
        <Textarea rows={2} placeholder="A label and a hint over two lines" />
      </Field>
      <Field label="Country" hint="You cannot change it.">
        <Input defaultValue="Portugal" disabled />
      </Field>
      <Field label={'a-long-word-without-a-break'.repeat(3)} hint={'a-long-word-without-a-break'.repeat(3)}>
        <Input />
      </Field>
      <Field label="Search" labelTone="eyebrow">
        <Input size="sm" placeholder="Name or email" />
      </Field>
      <Field label="Status" labelTone="eyebrow" hint="Of the invitation.">
        <NativeSelect size="sm" defaultValue="active">
          <option value="active">Active</option>
        </NativeSelect>
      </Field>
      <Field label="Archived" labelTone="eyebrow" layout="inline">
        <Checkbox checked />
      </Field>
      <Field label="Team" labelTone="eyebrow" required error="Choose a team.">
        <Input size="sm" />
      </Field>
      <Field label="Note" labelTone="eyebrow" optional>
        <Input size="sm" />
      </Field>
      <Field label="I accept the terms" layout="inline" required error="Accept the terms to go on.">
        <Checkbox checked={false} />
      </Field>
      <div className="grid justify-items-start gap-4">
        <Field label="Show archived projects" layout="inline">
          <Checkbox checked={false} />
        </Field>
        <Field label="Weekly digest" layout="inline" hint="Every Monday morning.">
          <Checkbox checked />
        </Field>
        <Field label="Weekly digest" layout="inline" hint="Your plan has none.">
          <Checkbox checked={false} disabled />
        </Field>
      </div>
      <div className="grid justify-items-start gap-4">
        <Field label="Show archived projects" layout="inline">
          <Switch checked={false} />
        </Field>
        <Field label="Weekly digest" layout="inline" hint="Every Monday morning.">
          <Switch checked />
        </Field>
        <Field label="A small switch" layout="inline">
          <Switch checked size="sm" />
        </Field>
        <Field label="A plain checkbox" layout="inline">
          <input type="checkbox" defaultChecked />
        </Field>
      </div>
      <div className="grid gap-4">
        <Field label="Weekly digest" layout="horizontal" hint="Every Monday morning.">
          <Switch checked />
        </Field>
        <Field label={longText} layout="horizontal" hint={longText}>
          <Switch checked={false} />
        </Field>
        <Field label="Seats" layout="horizontal" required error="Your plan has 5.">
          <Input size="sm" defaultValue="12" />
        </Field>
      </div>
      <div className="grid w-40 gap-4">
        <Field label="A narrow field" layout="horizontal" hint="The control goes below.">
          <Input size="sm" />
        </Field>
        <Field label="Team" labelTone="eyebrow" layout="horizontal" optional>
          <NativeSelect size="sm" defaultValue="design">
            <option value="design">Design</option>
          </NativeSelect>
        </Field>
      </div>
      <div className="grid justify-items-start gap-4">
        <Field label={longText} layout="inline" hint={longText}>
          <Checkbox checked />
        </Field>
        <Field label={longText} layout="inline">
          <Switch checked />
        </Field>
      </div>
    </div>
  ),
}

/** A brand's own field, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid w-80 gap-6"
      style={{
        '--rfr-field-label-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-field-label-font-size': '1rem',
        '--rfr-field-label-font-weight': '700',
        '--rfr-field-hint-font-size': '0.875rem',
        '--rfr-field-error-fg': 'hsl(var(--foreground))',
        '--rfr-field-required-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-field-gap': '0.625rem',
        '--rfr-field-gap-x': '0.75rem',
        '--rfr-input-height': '3rem',
      } as React.CSSProperties}
    >
      <Field label="Email" hint="We only use it to send sign-in links.">
        <Input placeholder="you@example.com" />
      </Field>
      <Field label="Phone" required error="Enter your phone number.">
        <Input type="tel" />
      </Field>
      <Field label="Weekly digest" layout="inline" hint="Every Monday morning.">
        <Switch checked />
      </Field>
      <Field label="Mentions" layout="horizontal" hint="An email for each.">
        <Switch checked />
      </Field>
    </div>
  ),
}

export const Stacked = { render: () => <FieldExamples section="stacked" /> }
export const ErrorAndMarks = { render: () => <FieldExamples section="error" /> }
export const Inline = { render: () => <FieldExamples section="inline" /> }
export const SettingsList = { render: () => <FieldExamples section="horizontal" /> }
export const FilterRow = { render: () => <FieldExamples section="row" /> }
export const NestedControl = { render: () => <FieldExamples section="nested" /> }
