'use client'

import { useState, type ReactNode } from 'react'
import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'

interface RadioExamplesProps {
  section: 'basic' | 'descriptions' | 'horizontal' | 'controlled' | 'disabled' | 'invalid'
}

function Frame({ children }: { children: ReactNode }) {
  return (
    <div className="flex flex-wrap justify-center gap-x-16 gap-y-8 rounded-xl border border-border bg-card p-8">
      {children}
    </div>
  )
}

/** A question with its choices below. */
function Question({ id, text, children }: { id: string; text: string; children: ReactNode }) {
  return (
    <div className="space-y-4">
      <p id={id} className="text-sm font-medium text-foreground">
        {text}
      </p>
      {children}
    </div>
  )
}

export function RadioExamples({ section }: RadioExamplesProps) {
  if (section === 'basic') {
    return (
      <Frame>
        <Question id="radio-delivery" text="Delivery">
          <RadioGroup aria-labelledby="radio-delivery" defaultValue="standard" name="delivery">
            <RadioItem value="standard">Standard, 5 to 7 working days</RadioItem>
            <RadioItem value="express">Express, 2 to 3 working days</RadioItem>
            <RadioItem value="overnight">Overnight, the next working day</RadioItem>
          </RadioGroup>
        </Question>
      </Frame>
    )
  }

  if (section === 'descriptions') {
    return (
      <Frame>
        <Question id="radio-access" text="Who can open this folder">
          <RadioGroup aria-labelledby="radio-access" defaultValue="team" name="access">
            <Choice value="you" title="Only you">
              Nobody else can see that it exists.
            </Choice>
            <Choice value="team" title="Your team">
              The 12 people in Design can edit it.
            </Choice>
            <Choice value="link" title="Anyone with the link">
              They can read it without signing in.
            </Choice>
          </RadioGroup>
        </Question>
      </Frame>
    )
  }

  if (section === 'horizontal') {
    return (
      <Frame>
        <Question id="radio-size" text="Size">
          <RadioGroup aria-labelledby="radio-size" defaultValue="md" orientation="horizontal" name="size">
            <RadioItem value="sm">Small</RadioItem>
            <RadioItem value="md">Medium</RadioItem>
            <RadioItem value="lg">Large</RadioItem>
          </RadioGroup>
        </Question>
      </Frame>
    )
  }

  if (section === 'controlled') {
    return <ControlledExample />
  }

  if (section === 'invalid') {
    return <InvalidExample />
  }

  if (section === 'disabled') {
    return (
      <Frame>
        <Question id="radio-payment" text="One option">
          <RadioGroup aria-labelledby="radio-payment" defaultValue="card" name="payment">
            <RadioItem value="card">Card</RadioItem>
            <RadioItem value="transfer">Bank transfer</RadioItem>
            <RadioItem value="cash" disabled>
              Cash, not for this address
            </RadioItem>
          </RadioGroup>
        </Question>
        <Question id="radio-region" text="The whole group">
          <RadioGroup aria-labelledby="radio-region" defaultValue="eu" name="region" disabled>
            <RadioItem value="eu">Europe</RadioItem>
            <RadioItem value="us">United States</RadioItem>
            <RadioItem value="asia">Asia</RadioItem>
          </RadioGroup>
        </Question>
      </Frame>
    )
  }

  return null
}

function Choice({ value, title, children }: { value: string; title: string; children: ReactNode }) {
  return (
    <RadioItem value={value}>
      <span className="block font-medium">{title}</span>
      <span className="block text-muted-foreground">{children}</span>
    </RadioItem>
  )
}

function InvalidExample() {
  const [value, setValue] = useState<string>()
  return (
    <Frame>
      <Question id="radio-reach" text="Delivery">
        <div>
          <RadioGroup
            aria-labelledby="radio-reach"
            aria-describedby={value ? undefined : 'radio-reach-error'}
            aria-invalid={!value}
            onValueChange={setValue}
            name="reach"
          >
            <RadioItem value="standard">Standard, 5 to 7 working days</RadioItem>
            <RadioItem value="express">Express, 2 to 3 working days</RadioItem>
          </RadioGroup>
          {!value && (
            <p id="radio-reach-error" className="mt-1.5 text-xs text-destructive-text">
              Choose how it should reach you.
            </p>
          )}
        </div>
      </Question>
    </Frame>
  )
}

const NEXT: Record<string, string> = {
  daily: 'The next one comes tomorrow at 9:00.',
  weekly: 'The next one comes on Monday at 9:00.',
  monthly: 'The next one comes on the 1st at 9:00.',
}

function ControlledExample() {
  const [value, setValue] = useState('weekly')
  return (
    <Frame>
      <Question id="radio-summary" text="Send me a summary">
        <RadioGroup aria-labelledby="radio-summary" value={value} onValueChange={setValue} name="summary">
          <RadioItem value="daily">Every day</RadioItem>
          <RadioItem value="weekly">Every week</RadioItem>
          <RadioItem value="monthly">Every month</RadioItem>
        </RadioGroup>
        <p className="text-sm text-muted-foreground">{NEXT[value]}</p>
      </Question>
    </Frame>
  )
}
