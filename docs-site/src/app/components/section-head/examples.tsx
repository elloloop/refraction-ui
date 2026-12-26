'use client'

import { SectionHead } from '@refraction-ui/react-section-head'

interface SectionHeadExamplesProps {
  section: 'centered' | 'left' | 'title'
}

export function SectionHeadExamples({ section }: SectionHeadExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-8 sm:p-12">
      {section === 'centered' && (
        <SectionHead
          kicker="Why teams stay"
          title="One home for all your work"
          lede="Plans, files and people, side by side. Nobody asks where anything is."
        />
      )}
      {section === 'left' && (
        <SectionHead
          align="left"
          kicker="Pricing"
          title="Pay for the people who work, not for the ones who look"
          lede="Guests read and comment for free, on every plan."
        />
      )}
      {section === 'title' && <SectionHead headingLevel={3} title="Questions people ask us" />}
    </div>
  )
}
