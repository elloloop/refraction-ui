'use client'

import { Card, CardDescription, CardHeader, CardTitle } from '@refraction-ui/react-card'
import { CardGrid } from '@refraction-ui/react-card-grid'

interface CardGridExamplesProps {
  section: 'columns-three' | 'columns-two'
}

const cards = [
  { title: 'Analytics', body: 'See what people use, and what they skip.' },
  { title: 'Automation', body: 'Wire up workflows without writing glue code.' },
  { title: 'Integrations', body: 'Connect the tools your team already uses.' },
  { title: 'Security', body: 'Single sign-on, audit logs and permissions.' },
  { title: 'Billing', body: 'Pay for what you use, on one clear invoice.' },
  { title: 'Support', body: 'Talk to a human whenever you get stuck.' },
]

export function CardGridExamples({ section }: CardGridExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-background p-8">
      <CardGrid columns={section === 'columns-two' ? 2 : 3}>
        {cards.map((c) => (
          <Card key={c.title}>
            <CardHeader>
              <CardTitle>{c.title}</CardTitle>
              <CardDescription>{c.body}</CardDescription>
            </CardHeader>
          </Card>
        ))}
      </CardGrid>
    </div>
  )
}
