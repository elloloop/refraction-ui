'use client'

import type { ReactNode } from 'react'
import { Breadcrumbs } from '@refraction-ui/react-breadcrumbs'

interface BreadcrumbsExamplesProps {
  section: 'basic' | 'path' | 'long'
}

/** The way to a product in a shop. */
const TRAIL = [
  { label: 'Home', href: '/' },
  { label: 'Furniture', href: '/furniture' },
  { label: 'Garden', href: '/furniture/garden' },
  { label: 'Tables', href: '/furniture/garden/tables' },
  { label: 'Folding table' },
]

function Frame({ children }: { children: ReactNode }) {
  return (
    <div
      className="space-y-6 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8"
      // The pages of these trails do not exist.
      onClick={(event) => {
        if (event.target instanceof Element && event.target.closest('a')) event.preventDefault()
      }}
    >
      {children}
    </div>
  )
}

function Example({ caption, children }: { caption: string; children: ReactNode }) {
  return (
    <div className="space-y-2">
      <span className="block text-xs font-medium text-muted-foreground">{caption}</span>
      {children}
    </div>
  )
}

export function BreadcrumbsExamples({ section }: BreadcrumbsExamplesProps) {
  if (section === 'basic') {
    return (
      <Frame>
        <div>
          <Breadcrumbs items={TRAIL} />
          <p className="mt-3 text-2xl font-semibold tracking-tight text-foreground">Folding table</p>
          <p className="mt-1 text-sm text-muted-foreground">Oiled acacia, for four people. Folds flat for the winter.</p>
        </div>
      </Frame>
    )
  }

  if (section === 'path') {
    return (
      <Frame>
        <Example caption="From /settings/team-members">
          <Breadcrumbs pathname="/settings/team-members" />
        </Example>
        <Example caption="With a name of your own for team-members">
          <Breadcrumbs pathname="/settings/team-members" labels={{ 'team-members': 'People' }} />
        </Example>
      </Frame>
    )
  }

  if (section === 'long') {
    return (
      <Frame>
        <Example caption="At most three steps">
          <Breadcrumbs items={TRAIL} maxItems={3} />
        </Example>
        <Example caption="Another separator">
          <Breadcrumbs items={TRAIL} separator="›" />
        </Example>
      </Frame>
    )
  }

  return null
}
