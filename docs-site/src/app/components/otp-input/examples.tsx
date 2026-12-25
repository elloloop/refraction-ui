'use client'

import { useId, useState } from 'react'
import { OtpInput, type OtpInputProps } from '@refraction-ui/react-otp-input'

interface OtpInputExamplesProps {
  section: 'lengths' | 'types' | 'states' | 'sizes' | 'paste'
}

/** A code with a name, and words under it when it is not accepted. */
export function Labelled({
  label,
  error,
  defaultValue = '',
  ...props
}: Omit<OtpInputProps, 'value' | 'onChange' | 'defaultValue'> & { label: string; error?: string; defaultValue?: string }) {
  const id = useId()
  const [value, setValue] = useState(defaultValue)
  return (
    <div>
      <span id={id} className="mb-1.5 block text-sm font-medium text-foreground">{label}</span>
      <OtpInput
        aria-labelledby={id}
        aria-describedby={error && `${id}-error`}
        aria-invalid={error ? true : undefined}
        value={value}
        onChange={setValue}
        {...props}
      />
      {error && (
        <p id={`${id}-error`} className="mt-1.5 text-xs text-[color:hsl(var(--destructive-text,var(--destructive)))]">
          {error}
        </p>
      )}
    </div>
  )
}

const frame = 'grid gap-6 rounded-xl border border-border bg-card p-8'

export function OtpInputExamples({ section }: OtpInputExamplesProps) {
  if (section === 'lengths') {
    return (
      <div className={frame}>
        <Labelled label="PIN" length={4} defaultValue="48" />
        <Labelled label="Code from your authenticator app" length={6} defaultValue="604" />
      </div>
    )
  }

  if (section === 'types') {
    return (
      <div className={frame}>
        <Labelled label="Digits only" type="number" defaultValue="6043" />
        <Labelled label="Letters and digits" type="text" defaultValue="K7Q" />
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className={frame}>
        <Labelled label="Small" size="sm" defaultValue="604" />
        <Labelled label="Default" defaultValue="604" />
        <Labelled label="Large" size="lg" defaultValue="604" />
      </div>
    )
  }

  if (section === 'paste') {
    return (
      <div className={frame}>
        <Labelled label="Code from the text message" />
      </div>
    )
  }

  return (
    <div className={frame}>
      <Labelled label="Code from the email" defaultValue="604318" error="This code has expired. Ask for a new one." />
      <Labelled label="Checking the code" defaultValue="604319" disabled />
    </div>
  )
}
