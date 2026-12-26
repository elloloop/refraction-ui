'use client'

import { Input } from '@refraction-ui/react-input'
import {
  InputGroup,
  InputGroupAddon,
  InputGroupText,
  InputGroupButton,
} from '@refraction-ui/react-input-group'
import { Glyph } from '../cast'

interface InputGroupExamplesProps {
  section: 'addons' | 'buttons' | 'states' | 'vertical'
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'
const label = 'mb-1.5 block text-sm font-medium text-foreground'
const help = 'mt-1.5 text-xs'

export function InputGroupExamples({ section }: InputGroupExamplesProps) {
  if (section === 'addons') {
    return (
      <div className={`grid gap-6 sm:grid-cols-2 ${frame}`}>
        <div>
          <label htmlFor="group-site" className={label}>
            Address of your shop
          </label>
          <InputGroup>
            <InputGroupText>https://</InputGroupText>
            <Input id="group-site" defaultValue="north-star" />
            <InputGroupText>.example.com</InputGroupText>
          </InputGroup>
        </div>
        <div>
          <label htmlFor="group-price" className={label}>
            Price
          </label>
          <InputGroup>
            <InputGroupText>$</InputGroupText>
            <Input id="group-price" inputMode="decimal" defaultValue="24.00" />
            <InputGroupAddon>per person</InputGroupAddon>
          </InputGroup>
        </div>
        <div>
          <label htmlFor="group-email" className={label}>
            Invite by email
          </label>
          <InputGroup>
            <InputGroupAddon>
              <Glyph name="people" />
            </InputGroupAddon>
            <Input id="group-email" type="email" placeholder="ada@example.com" />
            <InputGroupButton>Invite</InputGroupButton>
          </InputGroup>
        </div>
        <div>
          <label htmlFor="group-link" className={label}>
            Link to share
          </label>
          <InputGroup>
            <Input id="group-link" readOnly value="example.com/r/8f2k" />
            <InputGroupButton>Copy</InputGroupButton>
          </InputGroup>
        </div>
      </div>
    )
  }

  if (section === 'buttons') {
    return (
      <div className={`grid gap-6 sm:grid-cols-2 ${frame}`}>
        <InputGroup>
          <Input aria-label="Search the recipes" type="search" placeholder="Search the recipes" />
          <InputGroupButton aria-label="Search">
            <Glyph name="search" />
          </InputGroupButton>
        </InputGroup>
        <InputGroup>
          <Input aria-label="Email" type="email" placeholder="you@example.com" />
          <InputGroupButton>Subscribe</InputGroupButton>
        </InputGroup>
      </div>
    )
  }

  if (section === 'states') {
    return (
      <div className={`grid items-start gap-6 sm:grid-cols-3 ${frame}`}>
        <div>
          <label htmlFor="group-free" className={label}>
            Team name
          </label>
          <InputGroup>
            <InputGroupText>@</InputGroupText>
            <Input id="group-free" validationState="valid" defaultValue="north-star" aria-describedby="group-free-help" />
          </InputGroup>
          <p id="group-free-help" className={`${help} text-muted-foreground`}>
            This name is free.
          </p>
        </div>
        <div>
          <label htmlFor="group-taken" className={label}>
            Team name
          </label>
          <InputGroup>
            <InputGroupText>@</InputGroupText>
            <Input id="group-taken" validationState="invalid" defaultValue="lighthouse" aria-describedby="group-taken-help" />
          </InputGroup>
          <p id="group-taken-help" className={`${help} text-destructive-text`}>
            Another team has this name.
          </p>
        </div>
        <div>
          <label htmlFor="group-off" className={label}>
            Team name
          </label>
          <InputGroup>
            <InputGroupText>@</InputGroupText>
            <Input id="group-off" disabled defaultValue="harbor" />
            <InputGroupButton disabled>Claim</InputGroupButton>
          </InputGroup>
        </div>
      </div>
    )
  }

  if (section === 'vertical') {
    return (
      <div className={frame}>
        <InputGroup orientation="vertical" aria-label="Card" className="max-w-sm">
          <Input aria-label="Card number" inputMode="numeric" placeholder="1234 1234 1234 1234" />
          <Input aria-label="Name on the card" placeholder="Name on the card" />
          <InputGroupButton orientation="vertical">Save card</InputGroupButton>
        </InputGroup>
      </div>
    )
  }

  return null
}
