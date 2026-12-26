import type * as React from 'react'
import { Spinner } from '@refraction-ui/react-spinner'
import { SpinnerExamples } from './examples'

const meta = { title: 'Feedback/Spinner' }
export default meta

export const Sizes = { render: () => <SpinnerExamples section="sizes" /> }
export const Words = { render: () => <SpinnerExamples section="words" /> }

/** Every size on each surface, and in colours of its own. */
export const Everything = {
  render: () => (
    <div className="space-y-4">
      {['bg-background text-foreground', 'bg-card text-card-foreground', 'bg-muted text-muted-foreground', 'bg-primary text-primary-foreground'].map((surface) => (
        <div key={surface} className={`flex flex-wrap items-center gap-6 border border-border p-5 ${surface}`}>
          <Spinner size="sm" />
          <Spinner />
          <Spinner size="lg" />
          <Spinner className="h-12 w-12" />
        </div>
      ))}
      <Spinner className="text-primary" label="Loading the results" />
    </div>
  ),
}

/** A brand's own spinner, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex items-center gap-6"
      style={{
        '--rfr-spinner-fg': 'hsl(var(--primary))',
        '--rfr-spinner-track': 'hsl(var(--accent))',
        '--rfr-spinner-stroke-width': '3px',
        '--rfr-spinner-duration': '1.6s',
        '--rfr-spinner-size-sm': '1.25rem',
        '--rfr-spinner-size-md': '2rem',
        '--rfr-spinner-size-lg': '3.5rem',
      } as React.CSSProperties}
    >
      <Spinner size="sm" />
      <Spinner />
      <Spinner size="lg" />
    </div>
  ),
}
