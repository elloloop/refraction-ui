import type * as React from 'react'
import { SectionHead } from '@refraction-ui/react-section-head'
import { SectionHeadExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Marketing/SectionHead' }
export default meta

export const Centered = { render: () => <SectionHeadExamples section="centered" /> }
export const LeftAligned = {
  render: () => <SectionHeadExamples section="left" />,
}
export const TitleAlone = {
  render: () => <SectionHeadExamples section="title" />,
}

/** Every part on its own and together, both alignments, a long title, and too little room. */
export const Everything = {
  render: () => (
    <div className="grid gap-14">
      <SectionHead title="Build beautiful interfaces faster" />
      <SectionHead
        kicker="Open source"
        title="Designed for teams"
        lede="A library that grows with your product. Accessible, themeable, and made for the framework you use."
      />
      <SectionHead
        align="left"
        kicker="Open source"
        title="Designed for teams"
        lede="A library that grows with your product. Accessible, themeable, and made for the framework you use."
      />
      <SectionHead
        align="left"
        kicker="A longer story"
        title="Everything a product team needs from the first sketch to the thousandth customer"
      />
      <div className="w-64">
        <SectionHead kicker="On a phone" title="Internationalisation without surprises" lede="Every text finds its room." />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-section-head-width': '48rem',
        '--rfr-section-head-kicker-gap': '1rem',
        '--rfr-section-head-lede-gap': '1.25rem',
        '--rfr-section-head-kicker-fg': 'hsl(var(--muted-foreground))',
        '--rfr-section-head-kicker-font-size': '0.875rem',
        '--rfr-section-head-kicker-letter-spacing': '0.02em',
        '--rfr-section-head-title-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-section-head-title-font-size': '2.5rem',
        '--rfr-section-head-title-font-size-wide': '3.25rem',
        '--rfr-section-head-title-font-weight': '800',
        '--rfr-section-head-lede-font-size': '1.125rem',
      } as React.CSSProperties}
    >
      <SectionHead
        kicker="Open source"
        title="Designed for teams"
        lede="A library that grows with your product. Accessible, themeable, and made for the framework you use."
      />
    </div>
  ),
}
