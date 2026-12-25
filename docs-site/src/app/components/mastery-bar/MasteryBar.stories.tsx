import * as React from 'react'
import { MasteryBar } from '@refraction-ui/react-mastery-bar'
import { MasteryBarExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Chat & AI/MasteryBar' }
export default meta

export const Basic = { render: () => <MasteryBarExamples section="basic" /> }
export const WithLabels = {
  render: () => <MasteryBarExamples section="labeled" />,
}
export const Sizes = {
  render: () => <MasteryBarExamples section="sizes" />,
}

function Case({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <figure className="min-w-0">
      <figcaption className="mb-3 text-sm text-muted-foreground">{title}</figcaption>
      <div className="grid gap-4">{children}</div>
    </figure>
  )
}

export const Everything = {
  render: () => (
    <div className="grid max-w-3xl gap-x-12 gap-y-8 sm:grid-cols-2">
      <Case title="Nothing, almost nothing, almost all, all">
        {[0, 1, 50, 99, 100].map((value) => (
          <MasteryBar key={value} value={value} aria-label={`${value} percent`} />
        ))}
      </Case>
      <Case title="Small, medium and large, then muted">
        {(['sm', 'md', 'lg'] as const).map((size) => (
          <MasteryBar key={size} value={60} size={size} aria-label={size} />
        ))}
        {(['sm', 'md', 'lg'] as const).map((size) => (
          <MasteryBar key={size} value={60} size={size} muted aria-label={`${size}, muted`} />
        ))}
      </Case>
      <Case title="Both labels, one label">
        <MasteryBar value={82} leadingLabel="Fractions" label="82%" />
        <MasteryBar value={40} leadingLabel="Only what it is" />
        <MasteryBar value={64} label="Level 3 of 5" aria-label="Decimals" />
        <MasteryBar value={12} leadingLabel="Paused" label="12%" muted />
      </Case>
      <Case title="Long labels in little room">
        <div className="grid w-56 gap-4">
          <MasteryBar value={48} leadingLabel="Adding and subtracting fractions with unlike denominators" label="48%" />
          <MasteryBar value={48} leadingLabel="Donaudampfschifffahrtsgesellschaft" label="12 of 25 lessons" />
        </div>
      </Case>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="grid max-w-md gap-4"
      style={
        {
          '--rfr-mastery-bar-bg': 'hsl(var(--tertiary))',
          '--rfr-mastery-bar-muted-bg': 'hsl(var(--foreground))',
          '--rfr-mastery-bar-track-bg': 'hsl(var(--tertiary) / 0.2)',
          '--rfr-mastery-bar-radius': '2px',
          '--rfr-mastery-bar-height': '0.875rem',
          '--rfr-mastery-bar-font-size': 'var(--font-size-sm, 0.875rem)',
          '--rfr-mastery-bar-leading-label-font-weight': '700',
          '--rfr-mastery-bar-label-fg': 'hsl(var(--foreground))',
        } as React.CSSProperties
      }
    >
      <MasteryBar value={82} leadingLabel="Fractions" label="82%" />
      <MasteryBar value={35} leadingLabel="Decimals" label="35%" muted />
    </div>
  ),
}
