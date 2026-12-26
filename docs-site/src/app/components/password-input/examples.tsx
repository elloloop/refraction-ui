'use client'

import { useState } from 'react'
import { PasswordInput } from '@refraction-ui/react-password-input'

interface PasswordInputExamplesProps {
  section: 'basic' | 'validation' | 'reveal' | 'sizes'
}

/** The least number of characters of a password in these examples. */
const MIN_LENGTH = 12

export function PasswordInputExamples({ section }: PasswordInputExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-md space-y-1.5">
          <label htmlFor="password-input-password" className="block text-sm font-medium text-foreground">New password</label>
          <PasswordInput
            id="password-input-password"
            autoComplete="off"
            placeholder="Enter password"
            minLength={MIN_LENGTH}
            aria-describedby="password-input-password-hint"
          />
          <p id="password-input-password-hint" className="text-xs text-muted-foreground">
            At least {MIN_LENGTH} characters.
          </p>
        </div>
      </div>
    )
  }

  if (section === 'validation') {
    return <NewPassword />
  }

  if (section === 'reveal') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-md space-y-1.5">
          <label htmlFor="password-input-recovery" className="block text-sm font-medium text-foreground">Recovery key</label>
          <PasswordInput
            id="password-input-recovery"
            autoComplete="off"
            defaultValue="maple-orbit-lantern-42"
            revealLabel="Show recovery key"
            hideLabel="Hide recovery key"
          />
        </div>
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-md space-y-4">
          <PasswordInput size="sm" aria-label="Small password" autoComplete="off" placeholder="Small" />
          <PasswordInput aria-label="Default password" autoComplete="off" placeholder="Default" />
          <PasswordInput size="lg" aria-label="Large password" autoComplete="off" placeholder="Large" />
          <PasswordInput leadingIcon={<LockIcon />} aria-label="Password with an icon" autoComplete="off" placeholder="With an icon" />
          <PasswordInput readOnly aria-label="Read-only password" autoComplete="off" defaultValue="correct horse" />
          <PasswordInput disabled aria-label="Disabled password" autoComplete="off" defaultValue="correct horse" />
        </div>
      </div>
    )
  }

  return null
}

function LockIcon() {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="size-4">
      <rect width="18" height="11" x="3" y="11" rx="2" />
      <path d="M7 11V7a5 5 0 0 1 10 0v4" />
    </svg>
  )
}

function NewPassword() {
  const [password, setPassword] = useState('correct horse battery')
  const [repeated, setRepeated] = useState('correct horse')
  const longEnough = password.length >= MIN_LENGTH
  const same = repeated === password

  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <div className="max-w-md space-y-4">
        <div className="space-y-1.5">
          <label htmlFor="password-input-new" className="block text-sm font-medium text-foreground">New password</label>
          <PasswordInput
            id="password-input-new"
            autoComplete="off"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            validationState={longEnough ? 'valid' : 'invalid'}
            aria-describedby="password-input-new-hint"
          />
          <p
            id="password-input-new-hint"
            className={`text-xs ${longEnough ? 'text-muted-foreground' : 'text-destructive-text'}`}
          >
            {longEnough ? 'Long enough.' : `Use at least ${MIN_LENGTH} characters.`}
          </p>
        </div>
        <div className="space-y-1.5">
          <label htmlFor="password-input-repeat" className="block text-sm font-medium text-foreground">Repeat it</label>
          <PasswordInput
            id="password-input-repeat"
            autoComplete="off"
            value={repeated}
            onChange={(event) => setRepeated(event.target.value)}
            validationState={same ? 'valid' : 'invalid'}
            aria-describedby="password-input-repeat-hint"
          />
          <p
            id="password-input-repeat-hint"
            className={`text-xs ${same ? 'text-muted-foreground' : 'text-destructive-text'}`}
          >
            {same ? 'Both are the same.' : 'The two passwords are not the same.'}
          </p>
        </div>
      </div>
    </div>
  )
}
