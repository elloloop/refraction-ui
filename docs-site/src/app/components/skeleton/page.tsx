import { SkeletonExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const skeletonProps = [
  { name: 'shape', type: "'text' | 'circular' | 'rectangular' | 'rounded'", default: "'text'", description: 'A line, a circle, or a block with or without corners.' },
  { name: 'width', type: 'string | number', description: 'A number is pixels. Left out, it is as wide as its container.' },
  { name: 'height', type: 'string | number', description: 'A number is pixels. A line of text has a height of its own, a circle is as high as it is wide, and the other shapes need one.' },
  { name: 'animate', type: 'boolean', default: 'true', description: 'Whether it pulses. It never does for somebody who asked for less motion. `SkeletonText` takes it too.' },
  { name: 'lines', type: 'number', default: '3', description: 'For `SkeletonText`: how many lines.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const usageCode = `import { Skeleton, SkeletonText } from '@refraction-ui/react'

export function LoadingCard() {
  return (
    <div className="flex items-center gap-4">
      <Skeleton shape="circular" width={48} height={48} className="shrink-0" />
      <SkeletonText lines={2} className="flex-1" />
    </div>
  )
}`

const astroUsageCode = `---
import { Skeleton, SkeletonText } from '@refraction-ui/astro'
---

<div class="flex items-center gap-4">
  <Skeleton shape="circular" width={48} height={48} class="shrink-0" />
  <SkeletonText lines={2} class="flex-1" />
</div>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-skeleton-bg: hsl(var(--primary) / 0.2);
  --rfr-skeleton-radius: 0px;
  --rfr-skeleton-text-radius: 9999px;
  --rfr-skeleton-text-height: 0.625rem;
  --rfr-skeleton-duration: 1.2s;
}`

export default function SkeletonPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Skeleton</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A quiet placeholder in the shape of what is loading: a line of text, a circle or a block. <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">SkeletonText</code> draws a whole paragraph.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Each part has the size of what will stand there, so nothing moves when it arrives.
        </p>
        <SkeletonExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Shapes</h2>
        <p className="text-sm text-muted-foreground">A line of text, a circle, and a block with or without corners.</p>
        <SkeletonExamples section="shapes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Compositions</h2>
        <p className="text-sm text-muted-foreground">Put shapes together for a person, and take <code className="text-xs bg-muted px-1 rounded">SkeletonText</code> for a paragraph.</p>
        <SkeletonExamples section="compositions" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The fill, the corners, the height of a line and the pace are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">skeletonTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={skeletonProps} />
      </section>
    </div>
  )
}
