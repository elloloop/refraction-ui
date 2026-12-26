import type * as React from 'react'
import { BrandNetworkCell } from '@refraction-ui/react-brand-network-cell'
import { CardGrid } from '@refraction-ui/react-card-grid'
import { BrandNetworkCellExamples } from './examples'

const meta = { title: 'Marketing/BrandNetworkCell' }
export default meta

export const Row = {
  render: () => <BrandNetworkCellExamples section="row" />,
}

export const ThemeColours = {
  render: () => <BrandNetworkCellExamples section="theme" />,
}

/** With and without a brand's colours, a link, the current one, and a long domain. */
export const Everything = {
  render: () => (
    <CardGrid columns={3}>
      <BrandNetworkCell
        current
        glyph="S"
        domain="studio.example"
        body="In the colours of the theme."
        href="#studio"
      />
      <BrandNetworkCell
        glyph="L"
        glyphBg="#b45309"
        glyphColor="#ffffff"
        domain="library.example"
        body="In the colours of its own brand, with a longer text beside it."
        href="#library"
        linkLabel="Explore →"
      />
      <BrandNetworkCell glyph="P" domain="print.example" body="No link, so nothing below the text." />
      <BrandNetworkCell
        current
        glyph="AB"
        domain="a-very-long-name-for-a-product.workspace.example"
        body="The badge moves below a long domain."
        href="#long"
      />
    </CardGrid>
  ),
}

/** A brand's own cells, from custom properties alone. */
export const Branded = {
  render: () => (
    <CardGrid
      columns={2}
      className="max-w-2xl"
      style={{
        '--rfr-brand-network-cell-radius': '0px',
        '--rfr-brand-network-cell-border': 'hsl(var(--foreground))',
        '--rfr-brand-network-cell-current-border': 'hsl(var(--foreground))',
        '--rfr-brand-network-cell-shadow': 'none',
        '--rfr-brand-network-cell-padding': '1.5rem',
        '--rfr-brand-network-cell-glyph-size': '3rem',
        '--rfr-brand-network-cell-glyph-radius': '9999px',
        '--rfr-brand-network-cell-glyph-bg': 'hsl(var(--foreground))',
        '--rfr-brand-network-cell-glyph-fg': 'hsl(var(--background))',
        '--rfr-brand-network-cell-domain-font-size': '1.25rem',
        '--rfr-brand-network-cell-link-fg': 'hsl(var(--foreground))',
        '--rfr-brand-network-cell-badge-bg': 'transparent',
        '--rfr-brand-network-cell-badge-fg': 'hsl(var(--foreground))',
        '--rfr-brand-network-cell-badge-border': 'hsl(var(--foreground))',
        '--rfr-badge-radius': '0px',
      } as React.CSSProperties}
    >
      <BrandNetworkCell current glyph="S" domain="studio.example" body="Where your team draws." href="#studio" />
      <BrandNetworkCell glyph="L" domain="library.example" body="Every finished picture." href="#library" />
    </CardGrid>
  ),
}
