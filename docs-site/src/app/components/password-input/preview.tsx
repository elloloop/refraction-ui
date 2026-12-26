import { PasswordInput } from '@refraction-ui/react-password-input'

/** What the components page shows for PasswordInput. */
export default function Preview() {
  return (
    <div className="w-60 space-y-1.5">
      <label htmlFor="password-input-preview" className="block text-sm font-medium text-foreground">New password</label>
      <PasswordInput id="password-input-preview" autoComplete="off" validationState="valid" defaultValue="correct horse" />
      <p className="text-xs text-muted-foreground">Strong enough, and not seen in a leak.</p>
    </div>
  )
}
