'use client'

import * as React from 'react'
import { MarqueeStrip } from '@refraction-ui/react-marquee-strip'

interface MarqueeStripExamplesProps {
  section: 'static' | 'scrolling' | 'concept-tags'
}

/** The part of a page that a strip closes: the strip is as wide as the page and sits on its lower edge. */
function Page({ title, text, children }: { title: string; text: string; children: React.ReactNode }) {
  return (
    <div className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <div className="mx-auto max-w-md space-y-2 px-4 py-10 text-center">
        <p className="text-xl font-semibold leading-snug text-foreground">{title}</p>
        <p className="text-sm text-muted-foreground">{text}</p>
      </div>
      <div className="-mb-px">{children}</div>
    </div>
  )
}

export function MarqueeStripExamples({ section }: MarqueeStripExamplesProps) {
  if (section === 'static') {
    return (
      <Page title="Roasted on Tuesday, in your cup by Friday" text="Small batches from four farms, sent the day they cool.">
        <MarqueeStrip
          label="Poured at"
          items={['Harbour Kitchen', 'Café Lumen', 'The Long Table', 'Nine Elms Bakery']}
        />
      </Page>
    )
  }

  if (section === 'scrolling') {
    return (
      <Page title="One train, ten cities" text="Next summer’s timetable is out. Seats open on the first of March.">
        <MarqueeStrip
          scroll
          items={['Lisbon', 'Madrid', 'Barcelona', 'Lyon', 'Geneva', 'Milan', 'Ljubljana', 'Vienna', 'Prague', 'Copenhagen']}
        />
      </Page>
    )
  }

  if (section === 'concept-tags') {
    return (
      <Page title="How to read a weather map" text="Ten short lessons, each with a map from last week.">
        <MarqueeStrip
          label="Topics"
          items={[
            'Isobars',
            'High and low pressure',
            'Cold fronts',
            'Warm fronts',
            'Occluded fronts',
            'Wind barbs',
            'Dew point',
            'Cloud cover',
            'Rain and snow lines',
            'Reading the next day',
          ]}
        />
      </Page>
    )
  }

  return null
}
