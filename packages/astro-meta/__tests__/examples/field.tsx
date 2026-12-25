import { Field } from '@refraction-ui/react-field'
import { Input } from '@refraction-ui/react-input'
import { Switch } from '@refraction-ui/react-switch'

/** Astro cannot give the control an id, so the page does. */
export default (
  <div>
    <Field label="Work email" hint="For receipts and sign-in links." htmlFor="field-email">
      <Input id="field-email" type="email" placeholder="you@example.com" aria-describedby="field-email-hint" />
    </Field>
    <Field label="Password" hint="At least 12 characters." error="Use 12 characters or more." required htmlFor="field-password">
      <Input id="field-password" type="password" aria-invalid="true" aria-required="true" aria-describedby="field-password-error" />
    </Field>
    <Field label="Phone" optional htmlFor="field-phone">
      <Input id="field-phone" type="tel" />
    </Field>
    <Field label="Send me product news" layout="inline" htmlFor="field-news">
      <Switch id="field-news" checked />
    </Field>
    <Field label="Weekly digest" hint="Every Monday morning." layout="horizontal" htmlFor="field-digest">
      <Switch id="field-digest" checked aria-describedby="field-digest-hint" />
    </Field>
  </div>
)
