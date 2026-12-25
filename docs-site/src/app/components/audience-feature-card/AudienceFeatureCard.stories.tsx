import type * as React from 'react'
import { AudienceFeatureCard } from '@refraction-ui/react-audience-feature-card'
import { Badge } from '@refraction-ui/react-badge'
import { CardGrid } from '@refraction-ui/react-card-grid'
import { AudienceFeatureCardExamples } from './examples'

const meta = { title: 'Marketing/AudienceFeatureCard' }
export default meta

export const Row = {
  render: () => <AudienceFeatureCardExamples section="row" />,
}
export const Footers = {
  render: () => <AudienceFeatureCardExamples section="footer" />,
}

/** With and without a kicker and a footer, and with long text. */
export const Everything = {
  render: () => (
    <CardGrid columns={3}>
      <AudienceFeatureCard title="Only what is required" body="A title and a body." />
      <AudienceFeatureCard kicker="For teams" title="With a kicker" body="A few words above the title say who it is for." />
      <AudienceFeatureCard
        title="With a footer"
        body="It stays at the bottom, however short the text."
        footer={<Badge variant="secondary">Free during beta</Badge>}
      />
      <AudienceFeatureCard
        kicker="For everybody who looks after the shared workspace"
        title="Everything that changed in the settings since your last visit"
        body="quarterly-report-final-reviewed-and-approved-by-everybody-2026.pdf and 14 other files were moved."
        footer={<span className="text-muted-foreground">Updated on Monday</span>}
      />
    </CardGrid>
  ),
}

/** A brand's own card, from custom properties alone. */
export const Branded = {
  render: () => (
    <CardGrid
      columns={3}
      style={{
        '--rfr-audience-feature-card-radius': '0px',
        '--rfr-audience-feature-card-border-width': '3px 0px 0px',
        '--rfr-audience-feature-card-border': 'hsl(var(--foreground))',
        '--rfr-audience-feature-card-bg': 'transparent',
        '--rfr-audience-feature-card-shadow': 'none',
        '--rfr-audience-feature-card-padding': '1.25rem 0px',
        '--rfr-audience-feature-card-kicker-fg': 'hsl(var(--foreground))',
        '--rfr-audience-feature-card-kicker-font-size': '0.75rem',
        '--rfr-audience-feature-card-kicker-letter-spacing': '0px',
        '--rfr-audience-feature-card-title-font-size': '1.75rem',
        '--rfr-audience-feature-card-title-font-weight': '300',
        '--rfr-audience-feature-card-body-fg': 'hsl(var(--foreground))',
      } as React.CSSProperties}
    >
      <AudienceFeatureCard kicker="Individuals" title="Move fast" body="A toolkit designed for solo builders." />
      <AudienceFeatureCard kicker="Teams" title="Collaborate" body="Share components across the whole company." />
      <AudienceFeatureCard kicker="Enterprise" title="Stay in control" body="Audit logs and dedicated support." />
    </CardGrid>
  ),
}
