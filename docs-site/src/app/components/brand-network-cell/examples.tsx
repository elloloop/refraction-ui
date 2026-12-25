'use client'

import { BrandNetworkCell } from '@refraction-ui/react-brand-network-cell'
import { CardGrid } from '@refraction-ui/react-card-grid'

interface BrandNetworkCellExamplesProps {
  section: 'row' | 'theme'
}

export function BrandNetworkCellExamples({ section }: BrandNetworkCellExamplesProps) {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-background p-4 sm:p-8">
      {section === 'row' ? (
        <CardGrid columns={3}>
          <BrandNetworkCell
            glyph="S"
            glyphBg="#4f46e5"
            glyphColor="#ffffff"
            domain="Studio"
            body="Where your team draws, comments and signs off."
            current
          />
          <BrandNetworkCell
            glyph="L"
            glyphBg="#b45309"
            glyphColor="#ffffff"
            domain="Library"
            body="Every finished picture, ready to use again."
            href="https://library.example"
          />
          <BrandNetworkCell
            glyph="P"
            glyphBg="#0f766e"
            glyphColor="#ffffff"
            domain="Print"
            body="From the screen to paper, delivered to your door."
            href="https://print.example"
          />
        </CardGrid>
      ) : (
        <CardGrid columns={2} className="max-w-xl">
          <BrandNetworkCell
            glyph="D"
            domain="docs.example"
            body="Guides, and the answer to most questions."
            href="https://docs.example"
            linkLabel="Read the docs →"
          />
          <BrandNetworkCell
            glyph="C"
            domain="community.example"
            body="Ask, show your work and help others."
            href="https://community.example"
            linkLabel="Join in →"
          />
        </CardGrid>
      )}
    </div>
  )
}
