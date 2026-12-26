'use client'

import * as React from 'react'
import { Input } from '@refraction-ui/react-input'
import { Glyph } from '../cast'

interface InputExamplesProps {
  section: 'form' | 'sizes' | 'types' | 'states'
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'

/** A name above an input and a line of help or an error below it. */
function Labelled({ id, label, help, error, children }: {
  id: string
  label: string
  help?: string
  error?: string
  children: React.ReactNode
}) {
  return (
    <div>
      <label htmlFor={id} className="mb-1.5 block text-sm font-medium text-foreground">
        {label}
      </label>
      {children}
      {(help || error) && (
        <p id={`${id}-help`} className={`mt-1.5 text-xs ${error ? 'text-destructive-text' : 'text-muted-foreground'}`}>
          {error ?? help}
        </p>
      )}
    </div>
  )
}

export function InputExamples({ section }: InputExamplesProps) {
  if (section === 'form') {
    return (
      <div className={frame}>
        <div className="grid max-w-md gap-5">
          <Labelled id="input-workspace" label="Workspace name" help="You can change it later.">
            <Input id="input-workspace" defaultValue="Northwind Studio" aria-describedby="input-workspace-help" />
          </Labelled>
          <Labelled id="input-address" label="Web address" help="This address is free.">
            <Input
              id="input-address"
              validationState="valid"
              defaultValue="northwind.example.com"
              aria-describedby="input-address-help"
            />
          </Labelled>
          <Labelled id="input-billing" label="Billing email" error="The part after the @ is missing.">
            <Input
              id="input-billing"
              type="email"
              validationState="invalid"
              defaultValue="accounts@"
              aria-describedby="input-billing-help"
            />
          </Labelled>
        </div>
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className={`grid items-end gap-5 sm:grid-cols-3 ${frame}`}>
        <Labelled id="input-small" label="Small">
          <Input id="input-small" size="sm" leadingIcon={<Glyph name="search" />} placeholder="Search" />
        </Labelled>
        <Labelled id="input-default" label="Default">
          <Input id="input-default" leadingIcon={<Glyph name="search" />} placeholder="Search" />
        </Labelled>
        <Labelled id="input-large" label="Large">
          <Input id="input-large" size="lg" trailingIcon={<Glyph name="search" />} placeholder="Search" />
        </Labelled>
      </div>
    )
  }

  if (section === 'types') {
    return (
      <div className={`grid gap-5 sm:grid-cols-2 ${frame}`}>
        <Labelled id="input-email" label="Email">
          <Input id="input-email" type="email" placeholder="ada@example.com" />
        </Labelled>
        <Labelled id="input-password" label="Password">
          <Input id="input-password" type="password" defaultValue="early ferry" autoComplete="off" />
        </Labelled>
        <Labelled id="input-phone" label="Phone">
          <Input id="input-phone" type="tel" placeholder="+1 555 010 0199" />
        </Labelled>
        <Labelled id="input-website" label="Website">
          <Input id="input-website" type="url" placeholder="https://example.com" />
        </Labelled>
        <Labelled id="input-seats" label="Seats">
          <Input id="input-seats" type="number" min={1} defaultValue={12} />
        </Labelled>
        <Labelled id="input-recipes" label="Recipes">
          <Input id="input-recipes" type="search" placeholder="Soup, bread, plum cake" />
        </Labelled>
      </div>
    )
  }

  if (section === 'states') {
    return (
      <div className={`grid items-start gap-5 sm:grid-cols-2 ${frame}`}>
        <Labelled id="input-disabled" label="Coupon" help="Open once there is something in your cart.">
          <Input id="input-disabled" disabled placeholder="SUMMER" aria-describedby="input-disabled-help" />
        </Labelled>
        <Labelled id="input-readonly" label="Customer number" help="You can copy it, but not change it.">
          <Input id="input-readonly" readOnly value="NW-20418" aria-describedby="input-readonly-help" />
        </Labelled>
      </div>
    )
  }

  return null
}
