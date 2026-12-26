'use client'

import { useId, useState, type ReactNode } from 'react'
import { Select, SelectTrigger, SelectContent, SelectItem, SelectValue } from '@refraction-ui/react-select'
import { OpenList } from './open-list'

interface SelectExamplesProps {
  section: 'basic' | 'open' | 'sizes' | 'states'
}

const roles = ['Viewer', 'Commenter', 'Editor', 'Owner']
const zones = ['Lisbon', 'London', 'Lagos', 'Mumbai', 'Osaka', 'São Paulo']

interface FieldProps {
  label: string
  options: string[]
  chosen?: string
  size?: 'sm' | 'default' | 'lg'
  disabled?: boolean
  error?: string
  hint?: ReactNode
}

function Field({ label, options, chosen, size, disabled, error, hint }: FieldProps) {
  const [value, setValue] = useState(chosen)
  const id = useId()
  const wrong = error !== undefined && value === undefined
  return (
    <div className="flex min-w-0 flex-col gap-1.5">
      <label htmlFor={id} className="text-sm font-medium text-foreground">
        {label}
      </label>
      <Select value={value} onValueChange={setValue} disabled={disabled} placeholder="Choose one">
        <SelectTrigger
          id={id}
          size={size}
          aria-invalid={wrong || undefined}
          aria-describedby={wrong || hint ? `${id}-note` : undefined}
        >
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          {options.map((option) => (
            <SelectItem key={option} value={option}>
              {option}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
      {(wrong || hint) && (
        <p id={`${id}-note`} className={`text-xs ${wrong ? 'text-destructive-text' : 'text-muted-foreground'}`}>
          {wrong ? error : hint}
        </p>
      )}
    </div>
  )
}

export function SelectExamples({ section }: SelectExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-8">
      {section === 'basic' && (
        <div className="mx-auto grid max-w-xl gap-6 sm:grid-cols-2">
          <Field label="Role" options={roles} chosen="Editor" />
          <Field label="City" options={zones} />
        </div>
      )}
      {section === 'open' && (
        <div inert aria-hidden="true" className="mx-auto grid max-w-xl items-start gap-6 sm:grid-cols-2">
          <OpenList label="Roles" options={roles} chosen="Editor" highlighted="Commenter" className="w-full" />
          <OpenList
            label="Plans"
            options={['Free', 'Team', { label: 'Business, from March', disabled: true }]}
            chosen="Team"
            className="w-full"
          />
        </div>
      )}
      {section === 'sizes' && (
        <div className="grid items-end gap-6 sm:grid-cols-3">
          <Field size="sm" label="Small" options={roles} chosen="Viewer" />
          <Field label="Default" options={roles} chosen="Commenter" />
          <Field size="lg" label="Large" options={roles} chosen="Editor" />
        </div>
      )}
      {section === 'states' && (
        <div className="mx-auto grid max-w-xl items-start gap-6 sm:grid-cols-2">
          <Field label="Reviewer" options={['Amara', 'Jonas', 'Mei']} error="Choose who reads it first." />
          <Field label="Plan" options={['Free', 'Team']} chosen="Team" disabled hint="Only an owner can change the plan." />
        </div>
      )}
    </div>
  )
}
