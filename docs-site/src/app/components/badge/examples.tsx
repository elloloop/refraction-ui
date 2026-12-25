'use client'

import type { ReactNode } from 'react'
import { Badge, type BadgeVariant } from '@refraction-ui/react-badge'
import { Glyph } from '../cast'

interface BadgeExamplesProps {
  section: 'variants' | 'sizes' | 'semantic' | 'content'
}

/** Each variant with a word it suits. */
const VARIANTS: { variant: BadgeVariant; label: string }[] = [
  { variant: 'default', label: 'New' },
  { variant: 'secondary', label: 'Draft' },
  { variant: 'outline', label: 'Read only' },
  { variant: 'success', label: 'Paid' },
  { variant: 'warning', label: 'Due soon' },
  { variant: 'destructive', label: 'Overdue' },
]

const ROLES: { variant: BadgeVariant; label: string }[] = [
  { variant: 'tertiary', label: 'Beta' },
  { variant: 'positive', label: 'On track' },
  { variant: 'caution', label: 'At risk' },
  { variant: 'done', label: 'Shipped' },
]

function Row({ children }: { children: ReactNode }) {
  return (
    <div className="flex flex-wrap items-end gap-6 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      {children}
    </div>
  )
}

function Example({ caption, children }: { caption: string; children: ReactNode }) {
  return (
    <div className="flex flex-col items-center gap-2.5">
      {children}
      <span className="text-xs font-medium text-muted-foreground">{caption}</span>
    </div>
  )
}

export function BadgeExamples({ section }: BadgeExamplesProps) {
  if (section === 'variants' || section === 'semantic') {
    return (
      <Row>
        {(section === 'variants' ? VARIANTS : ROLES).map(({ variant, label }) => (
          <Example key={variant} caption={variant}>
            <Badge variant={variant}>{label}</Badge>
          </Example>
        ))}
      </Row>
    )
  }

  if (section === 'content') {
    return (
      <Row>
        <Example caption="An icon">
          <Badge variant="success">
            <Glyph name="check" className="size-3" />
            Verified
          </Badge>
        </Example>
        <Example caption="A count">
          <Badge>8</Badge>
        </Example>
        <Example caption="A link">
          <Badge variant="outline" asChild>
            <a href="#props">Release notes</a>
          </Badge>
        </Example>
      </Row>
    )
  }

  if (section === 'sizes') {
    return (
      <Row>
        <Example caption="sm">
          <Badge size="sm">New</Badge>
        </Example>
        <Example caption="md">
          <Badge size="md">New</Badge>
        </Example>
      </Row>
    )
  }

  return null
}
