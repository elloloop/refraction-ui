'use client'

import { AudienceFeatureCard } from '@refraction-ui/react-audience-feature-card'
import { Badge } from '@refraction-ui/react-badge'
import { Button } from '@refraction-ui/react-button'
import { CardGrid } from '@refraction-ui/react-card-grid'

interface AudienceFeatureCardExamplesProps {
  section: 'row' | 'footer'
}

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-background p-4 sm:p-8'

const link =
  'rounded-sm font-medium text-primary-text underline-offset-4 hover:underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring'

export function AudienceFeatureCardExamples({ section }: AudienceFeatureCardExamplesProps) {
  if (section === 'row') {
    return (
      <div className={card}>
        <CardGrid columns={3}>
          <AudienceFeatureCard
            kicker="For you"
            title="Move fast"
            body="Write down an idea and share it the same day."
            footer={
              <a href="#free" className={link}>
                Start for free →
              </a>
            }
          />
          <AudienceFeatureCard
            kicker="For teams"
            title="Plan together"
            body="One board for everybody, from the first sketch to the last check, with every decision beside the work it is about."
            footer={
              <a href="#teams" className={link}>
                See team plans →
              </a>
            }
          />
          <AudienceFeatureCard
            kicker="For companies"
            title="Stay in control"
            body="Single sign-on, an audit log and a person who answers when you call."
            footer={
              <a href="#sales" className={link}>
                Contact sales →
              </a>
            }
          />
        </CardGrid>
      </div>
    )
  }

  if (section === 'footer') {
    return (
      <div className={card}>
        <CardGrid columns={3}>
          <AudienceFeatureCard
            kicker="For schools"
            title="Teach with it"
            body="A room for every class, and nothing to install."
            footer={<Badge variant="success">Free for teachers</Badge>}
          />
          <AudienceFeatureCard
            kicker="For studios"
            title="Show the work"
            body="Send a client one link instead of ten files."
            footer={
              <Button size="sm" variant="outline">
                Try a demo
              </Button>
            }
          />
          <AudienceFeatureCard
            title="Only a title and a body"
            body="Leave out the words above the title and the footer, and the card closes up."
          />
        </CardGrid>
      </div>
    )
  }

  return null
}
