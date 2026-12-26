import { SpinnerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const spinnerProps = [
  { name: 'size', type: "'sm' | 'md' | 'lg'", default: "'md'", description: '16, 24 or 40 pixels. `sm` is as large as the spinner in a Button.' },
  { name: 'label', type: 'string', default: "'Loading'", description: 'What a screen reader says while it turns. An empty one hides the spinner from it, for a spinner beside words that say the same. An `aria-label` is treated the same way.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes, such as `text-primary` for another colour.' },
]

const usageCode = `import { Spinner } from '@refraction-ui/react'

export function Results({ loading, children }) {
  if (loading) return <Spinner label="Loading the results" />
  return children
}`

const astroUsageCode = `---
import { Spinner } from '@refraction-ui/astro'
---

<Spinner label="Loading the results" />`

const wordsCode = `<p role="status" className="inline-flex items-center gap-2">
  <Spinner size="sm" label="" />
  Saving the plan
</p>`

const astroWordsCode = `<p role="status" class="inline-flex items-center gap-2">
  <Spinner size="sm" label="" />
  Saving the plan
</p>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-spinner-fg: hsl(var(--primary));
  --rfr-spinner-track-opacity: 0.15;
  --rfr-spinner-stroke-width: 3px;
  --rfr-spinner-duration: 1.4s;
  --rfr-spinner-size-md: 1.75rem;
}`

export default function SpinnerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Spinner</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A ring that turns while something goes on and nobody can say how long it takes. Where the shape of what comes is
          known, a Skeleton tells more; where the length is known, a Progress Display does.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          It takes the colour of the text around it. For somebody who asked for less motion it stands still.
        </p>
        <SpinnerExamples section="sizes" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Beside words</h2>
        <p className="text-sm text-muted-foreground">
          Give it an empty <code className="text-xs bg-muted px-1 rounded">label</code> where words beside it say what goes
          on, so that a screen reader says it once.
        </p>
        <SpinnerExamples section="words" />
        <CodeBlock frameworks={{ react: wordsCode, astro: astroWordsCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, sizes, thickness and pace are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">spinnerTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={spinnerProps} />
      </section>
    </div>
  )
}
