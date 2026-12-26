'use client'

import * as React from 'react'
import { Field } from '@refraction-ui/react-field'
import { Input } from '@refraction-ui/react-input'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { Switch } from '@refraction-ui/react-switch'
import { NativeSelect } from '@refraction-ui/react-native-select'
import { Button } from '@refraction-ui/react-button'

interface FieldExamplesProps {
  section: 'stacked' | 'error' | 'inline' | 'horizontal' | 'row' | 'nested'
}

export function FieldExamples({ section }: FieldExamplesProps) {
  if (section === 'stacked') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <div className="max-w-sm space-y-5">
          <Field label="Email" hint="We only use it to send sign-in links.">
            <Input type="email" placeholder="you@example.com" />
          </Field>
          <Field label="Display name">
            <Input placeholder="Your name, as others see it" />
          </Field>
        </div>
      </div>
    )
  }

  if (section === 'error') {
    return <ErrorExample />
  }

  if (section === 'inline') {
    return <InlineExample />
  }

  if (section === 'horizontal') {
    return <SettingsExample />
  }

  if (section === 'row') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
        <div className="flex flex-wrap items-end gap-3">
          <Field label="Search" labelTone="eyebrow" grow>
            <Input size="sm" placeholder="Name or email" />
          </Field>
          <Field label="Status" labelTone="eyebrow">
            <NativeSelect size="sm" defaultValue="active">
              <option value="active">Active</option>
              <option value="invited">Invited</option>
              <option value="suspended">Suspended</option>
            </NativeSelect>
          </Field>
          <Button size="sm" variant="outline">
            Apply
          </Button>
        </div>
      </div>
    )
  }

  if (section === 'nested') {
    return <NestedExample />
  }

  return null
}

function ErrorExample() {
  const [email, setEmail] = React.useState('ada.example.com')
  const wrong = /.+@.+\..+/.test(email) ? undefined : 'Enter an address such as ada@example.com.'
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <div className="max-w-sm space-y-5">
        <Field label="Email" required hint="We only use it to send sign-in links." error={wrong}>
          <Input type="email" value={email} onChange={(event) => setEmail(event.target.value)} />
        </Field>
        <Field label="Phone" optional>
          <Input type="tel" />
        </Field>
      </div>
    </div>
  )
}

function InlineExample() {
  const [archived, setArchived] = React.useState<boolean | 'indeterminate'>(false)
  const [digest, setDigest] = React.useState(true)
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <div className="flex flex-col gap-4">
        <Field label="Show archived projects" layout="inline">
          <Checkbox checked={archived} onCheckedChange={setArchived} />
        </Field>
        <Field
          label="Weekly digest"
          layout="inline"
          hint="A summary of activity, every Monday morning."
        >
          <Switch checked={digest} onCheckedChange={setDigest} />
        </Field>
      </div>
    </div>
  )
}

function SettingsExample() {
  const [digest, setDigest] = React.useState(true)
  const [mentions, setMentions] = React.useState(false)
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <div className="max-w-xl divide-y divide-border [&>*]:py-4 [&>*:first-child]:pt-0 [&>*:last-child]:pb-0">
        <Field label="Weekly digest" hint="A summary of activity, every Monday morning." layout="horizontal">
          <Switch checked={digest} onCheckedChange={setDigest} />
        </Field>
        <Field label="Mentions" hint="An email when somebody names you in a comment." layout="horizontal">
          <Switch checked={mentions} onCheckedChange={setMentions} />
        </Field>
        <Field label="Who can invite people" hint="Guests never can." layout="horizontal">
          <NativeSelect defaultValue="admins">
            <option value="admins">Admins only</option>
            <option value="members">Every member</option>
          </NativeSelect>
        </Field>
      </div>
    </div>
  )
}

function NestedExample() {
  const [visible, setVisible] = React.useState(false)
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <div className="max-w-sm">
        <Field label="Password" hint="At least 12 characters.">
          {(control) => (
            // The button as high as the input beside it.
            <div
              className="flex gap-2"
              style={{ '--rfr-button-height': 'var(--input-height,2.5rem)' } as React.CSSProperties}
            >
              <Input type={visible ? 'text' : 'password'} {...control} />
              <Button
                type="button"
                variant="outline"
                aria-pressed={visible}
                onClick={() => setVisible((v) => !v)}
              >
                {visible ? 'Hide' : 'Show'}
              </Button>
            </div>
          )}
        </Field>
      </div>
    </div>
  )
}
