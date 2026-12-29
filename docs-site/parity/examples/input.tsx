import { Input } from '@refraction-ui/react-input'
import type { Examples } from '../main'
import { Mail } from '../icons'

const column = 'flex w-80 max-w-full flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <Input aria-label="Empty" placeholder="Your name" />
      <Input aria-label="Filled" defaultValue="Ada Lovelace" />
      <Input aria-label="Long" defaultValue="A value that is much longer than the room there is for it in this field" />
      <Input aria-label="Valid" validationState="valid" defaultValue="ada@example.com" />
      <Input aria-label="Invalid" validationState="invalid" defaultValue="ada@" />
      <Input aria-label="Read-only" readOnly defaultValue="Read-only value" />
      <Input aria-label="Disabled" disabled defaultValue="Disabled value" />
      <Input aria-label="Password" type="password" defaultValue="correct horse" />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <Input size="sm" aria-label="Small" defaultValue="Small" />
      <Input aria-label="Default" defaultValue="Default" />
      <Input size="lg" aria-label="Large" defaultValue="Large" />
    </div>
  ),
  icons: () => (
    <div className={column}>
      <Input aria-label="Leading" leadingIcon={<Mail />} placeholder="you@example.com" />
      <Input aria-label="Trailing" trailingIcon={<Mail />} defaultValue="ada@example.com" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Input aria-label="Mirrored empty" placeholder="Your name" />
      <Input aria-label="Mirrored valid" validationState="valid" defaultValue="ada@example.com" />
      <Input aria-label="Mirrored leading" leadingIcon={<Mail />} defaultValue="Ada Lovelace" />
      <Input aria-label="Mirrored long" defaultValue="A value that is much longer than the room there is for it in this field" />
    </div>
  ),
}
export default examples
