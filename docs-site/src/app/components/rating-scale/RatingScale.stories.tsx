import type * as React from 'react'
import { RatingScale } from '@refraction-ui/react-rating-scale'
import { RatingScaleExamples } from './examples'

const meta = { title: 'Inputs/RatingScale' }
export default meta

export const Basic = { render: () => <RatingScaleExamples section="basic" /> }
export const Labeled = {
  render: () => <RatingScaleExamples section="labeled" />,
}
export const Controlled = {
  render: () => <RatingScaleExamples section="controlled" />,
}

const agreement = ['Strongly disagree', 'Disagree', 'Neutral', 'Agree', 'Strongly agree'].map((label, index) => ({ value: index + 1, label }))

/** Both sizes: nothing chosen, chosen, end labels, words, two digits, a narrow place, and disabled. */
export const Everything = {
  render: () => (
    <div className="space-y-8">
      {(['md', 'sm'] as const).map((size) => (
        <div key={size} className="flex flex-col items-start gap-4">
          <RatingScale aria-label="Nothing chosen" size={size} />
          <RatingScale aria-label="End labels" size={size} defaultValue={4} minLabel="Not at all likely" maxLabel="Very likely" />
          <RatingScale aria-label="Up to 10" size={size} count={10} defaultValue={10} />
          <RatingScale aria-label="Agreement" size={size} points={agreement} defaultValue={2} />
          <RatingScale aria-label="Disabled" size={size} defaultValue={3} disabled />
          <div className="w-60">
            <RatingScale aria-label="Narrow" size={size} points={agreement} defaultValue={5} />
          </div>
        </div>
      ))}
    </div>
  ),
}

/** A brand's own scale, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-rating-scale-item-size': '3rem',
        '--rfr-rating-scale-item-gap': '0.5rem',
        '--rfr-rating-scale-item-radius': 'var(--radius-pill, 9999px)',
        '--rfr-rating-scale-item-border': 'hsl(var(--foreground))',
        '--rfr-rating-scale-item-border-width': '2px',
        '--rfr-rating-scale-item-bg-checked': 'hsl(var(--foreground))',
        '--rfr-rating-scale-item-fg-checked': 'hsl(var(--background))',
        '--rfr-rating-scale-item-font-size': '1rem',
      } as React.CSSProperties}
    >
      <RatingScale aria-label="Rating" defaultValue={4} minLabel="Poor" maxLabel="Great" />
    </div>
  ),
}
