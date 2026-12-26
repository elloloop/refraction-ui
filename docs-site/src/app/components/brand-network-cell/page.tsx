import { BrandNetworkCellExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const brandNetworkCellProps = [
  { name: 'glyph', type: 'string', description: 'One or two letters that stand for the product.' },
  { name: 'glyphBg', type: 'string', description: 'Fill of the glyph, in any CSS colour. Without it, a soft tint of the theme.' },
  { name: 'glyphColor', type: 'string', description: 'Colour of the letters. Set it together with `glyphBg`, so that they stay readable.' },
  { name: 'domain', type: 'string', description: 'The name of the product, or its address. It also names the cell for a screen reader.' },
  { name: 'body', type: 'string', description: 'What the product is for, in a sentence.' },
  { name: 'href', type: 'string', description: 'Where the product is. The whole cell leads there. Without it there is no link.' },
  { name: 'linkLabel', type: 'string', default: "'Visit →'", description: 'Text of the link at the bottom of the cell.' },
  { name: 'current', type: 'boolean', default: 'false', description: 'Marks the product the reader is on, with an outline and “You are here”.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the cell. It is `class` in Astro.' },
]

const usageCode = `import { BrandNetworkCell, CardGrid } from '@refraction-ui/react'

export function Products() {
  return (
    <CardGrid columns={2}>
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
    </CardGrid>
  )
}`

const astroUsageCode = `---
import { BrandNetworkCell, CardGrid } from '@refraction-ui/astro'
---

<CardGrid columns={2}>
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
</CardGrid>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-brand-network-cell-radius: 0px;
  --rfr-brand-network-cell-border: hsl(var(--foreground));
  --rfr-brand-network-cell-padding: 1.5rem;
  --rfr-brand-network-cell-glyph-radius: 9999px;
  --rfr-brand-network-cell-glyph-size: 3rem;
}`

export default function BrandNetworkCellPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Brand Network Cell</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One of your products beside the others, for a row that tells people what else you make.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A row of products</h2>
        <p className="text-sm text-muted-foreground">
          Each glyph has the colours of its own product. The product you are on is outlined, and says so. A cell with a
          link leads there from anywhere in it.
        </p>
        <BrandNetworkCellExamples section="row" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In the colours of the theme</h2>
        <p className="text-sm text-muted-foreground">
          Leave the two colours out, and the glyph takes a soft tint of the theme. The link can say what it leads to.
        </p>
        <BrandNetworkCellExamples section="theme" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, corners, lines, shadow, sizes and room are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">brandNetworkCellTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={brandNetworkCellProps} />
      </section>
    </div>
  )
}
