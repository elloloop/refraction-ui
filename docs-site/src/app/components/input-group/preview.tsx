import { Input } from '@refraction-ui/react-input'
import { InputGroup, InputGroupButton, InputGroupText } from '@refraction-ui/react-input-group'

/** What the components page shows for InputGroup. */
export default function Preview() {
  return (
    <InputGroup className="w-60">
      <InputGroupText>@</InputGroupText>
      <Input aria-label="Team name" defaultValue="north-star" />
      <InputGroupButton>Claim</InputGroupButton>
    </InputGroup>
  )
}
