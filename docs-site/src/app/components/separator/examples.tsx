'use client'

import type { ReactNode } from 'react'
import { Button } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import { Separator } from '@refraction-ui/react-separator'

interface SeparatorExamplesProps {
  section: 'basic' | 'labeled' | 'vertical' | 'subtle'
}

const notes = [
  { title: 'Pier closed', text: 'Gusts of 52 knots at noon. It opened again on Thursday at seven.' },
  { title: 'East light', text: 'Out from 02:10 to 03:40. The lamp is new, and the old one goes to the museum.' },
  { title: 'Spring tide', text: 'Thursday at 11:20. The lower car park is under water for about an hour.' },
]

const Note = ({ title, text }: { title: string; text: string }) => (
  <div className="space-y-1">
    <p className="text-sm font-medium text-foreground">{title}</p>
    <p className="text-sm text-muted-foreground">{text}</p>
  </div>
)

const Notes = ({ between }: { between: ReactNode }) => (
  <div className="mx-auto max-w-md space-y-4">
    <Note {...notes[0]} />
    {between}
    <Note {...notes[1]} />
    {between}
    <Note {...notes[2]} />
  </div>
)

export function SeparatorExamples({ section }: SeparatorExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-8">
      {section === 'basic' && <Notes between={<Separator />} />}
      {section === 'subtle' && <Notes between={<Separator tone="subtle" />} />}
      {section === 'labeled' && (
        <div className="mx-auto max-w-xs space-y-4">
          <Button className="w-full">Use a passkey</Button>
          <Separator label="or" />
          <Input type="email" aria-label="Email" placeholder="name@example.com" />
          <Button variant="outline" className="w-full">
            Send me a link
          </Button>
        </div>
      )}
      {section === 'vertical' && (
        <div className="flex flex-wrap items-center justify-center gap-x-4 gap-y-2 text-sm text-muted-foreground">
          <span className="font-medium text-foreground">Harbour report</span>
          <Separator orientation="vertical" />
          <span>12 October</span>
          <Separator orientation="vertical" />
          <span>4 min read</span>
        </div>
      )}
    </div>
  )
}
