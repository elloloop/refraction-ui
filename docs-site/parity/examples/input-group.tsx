import { Input } from '@refraction-ui/react-input'
import { InputGroup, InputGroupAddon, InputGroupButton, InputGroupText } from '@refraction-ui/react-input-group'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

const column = 'flex w-80 max-w-full flex-col gap-4'

const examples: Examples = {
  parts: () => (
    <div className={column}>
      <InputGroup>
        <InputGroupText>https://</InputGroupText>
        <Input aria-label="Website" placeholder="example.com" />
      </InputGroup>
      <InputGroup>
        <Input aria-label="Amount" defaultValue="120" />
        <InputGroupAddon>USD</InputGroupAddon>
      </InputGroup>
      <InputGroup>
        <InputGroupAddon><span className="flex size-4"><Mail /></span></InputGroupAddon>
        <Input aria-label="Email" placeholder="ada@example.com" />
      </InputGroup>
      <InputGroup>
        <Input aria-label="Handle" defaultValue="grace" />
        <InputGroupButton>Check</InputGroupButton>
      </InputGroup>
      <InputGroup>
        <InputGroupText>$</InputGroupText>
        <Input aria-label="Price" defaultValue="40" />
        <InputGroupText>per month</InputGroupText>
        <InputGroupButton aria-label="Add"><span className="flex size-4"><Plus /></span></InputGroupButton>
      </InputGroup>
      <InputGroup>
        <InputGroupAddon>A much longer label</InputGroupAddon>
        <Input aria-label="Long" defaultValue="A value that is much longer than the room there is" />
      </InputGroup>
    </div>
  ),
  states: () => (
    <div className={column}>
      <InputGroup>
        <InputGroupAddon>@</InputGroupAddon>
        <Input aria-label="Invalid" validationState="invalid" defaultValue="ada lovelace" />
      </InputGroup>
      <InputGroup>
        <InputGroupAddon>@</InputGroupAddon>
        <Input aria-label="Valid" validationState="valid" defaultValue="ada" />
      </InputGroup>
      <InputGroup>
        <InputGroupAddon>@</InputGroupAddon>
        <Input aria-label="Read-only" readOnly defaultValue="ada" />
        <InputGroupButton>Copy</InputGroupButton>
      </InputGroup>
      <InputGroup>
        <InputGroupAddon>@</InputGroupAddon>
        <Input aria-label="Disabled" disabled defaultValue="ada" />
        <InputGroupButton disabled>Save</InputGroupButton>
      </InputGroup>
    </div>
  ),
  column: () => (
    <div className={column}>
      <InputGroup orientation="vertical">
        <InputGroupAddon orientation="vertical">Message</InputGroupAddon>
        <Input aria-label="Subject" placeholder="Subject" />
        <Input aria-label="Body" placeholder="Body" />
        <InputGroupButton orientation="vertical">Send</InputGroupButton>
      </InputGroup>
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <InputGroup>
        <InputGroupAddon>@</InputGroupAddon>
        <Input size="sm" aria-label="Small" defaultValue="Small" />
        <InputGroupButton>Go</InputGroupButton>
      </InputGroup>
      <InputGroup>
        <InputGroupAddon>@</InputGroupAddon>
        <Input size="lg" aria-label="Large" defaultValue="Large" />
        <InputGroupButton>Go</InputGroupButton>
      </InputGroup>
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <InputGroup>
        <InputGroupText>https://</InputGroupText>
        <Input aria-label="Website" placeholder="example.com" />
        <InputGroupButton>Check</InputGroupButton>
      </InputGroup>
      <InputGroup>
        <Input aria-label="Amount" defaultValue="120" />
        <InputGroupAddon>USD</InputGroupAddon>
      </InputGroup>
    </div>
  ),
}
export default examples
