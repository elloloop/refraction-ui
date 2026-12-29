import { PasswordInput } from '@refraction-ui/react-password-input'
import type { Examples } from '../main'
import { Mail } from '../icons'

const column = 'flex w-80 max-w-full flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <PasswordInput aria-label="Empty" placeholder="Password" />
      <PasswordInput aria-label="Filled" defaultValue="correct horse" />
      <PasswordInput aria-label="Long" defaultValue="a very long passphrase that is wider than the room there is for it here" />
      <PasswordInput aria-label="Valid" validationState="valid" defaultValue="correct horse" />
      <PasswordInput aria-label="Invalid" validationState="invalid" defaultValue="abc" />
      <PasswordInput aria-label="Read-only" readOnly defaultValue="correct horse" />
      <PasswordInput aria-label="Disabled" disabled defaultValue="correct horse" />
      <PasswordInput aria-label="Leading" leadingIcon={<Mail />} placeholder="With an icon" />
    </div>
  ),
  one: () => (
    <div className={column}>
      <PasswordInput aria-label="Secret" defaultValue="correct horse" />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <PasswordInput size="sm" aria-label="Small" defaultValue="Small" />
      <PasswordInput aria-label="Default" defaultValue="Default" />
      <PasswordInput size="lg" aria-label="Large" defaultValue="Large" />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <PasswordInput aria-label="Secret" defaultValue="correct horse" />
      <PasswordInput aria-label="Empty" placeholder="Password" />
    </div>
  ),
}
export default examples
