import { BrowserChromeMockExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const browserChromeMockProps = [
  { name: 'url', type: 'string', description: 'The address. Its domain is bold, and a long one is cut at its end.' },
  { name: 'status', type: "'live' | 'rec'", description: 'What is happening in the window: `live` in the success colour, or `rec` in the destructive one with a pulsing dot.' },
  { name: 'children', type: 'ReactNode', description: 'The page in the window. It fills the width, without room of its own.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the window. It is `class` in Astro.' },
]

const usageCode = `import { BrowserChromeMock } from '@refraction-ui/react'

export function Screenshot() {
  return (
    <BrowserChromeMock url="app.example.com/dashboard" status="live">
      <img src="/dashboard.png" alt="The dashboard, with the visitors of this week" />
    </BrowserChromeMock>
  )
}`

const astroUsageCode = `---
import { BrowserChromeMock } from '@refraction-ui/astro'
---

<BrowserChromeMock url="app.example.com/dashboard" status="live">
  <img src="/dashboard.png" alt="The dashboard, with the visitors of this week" />
</BrowserChromeMock>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-browser-chrome-mock-radius: 1.25rem;
  --rfr-browser-chrome-mock-bar-bg: hsl(var(--primary));
  --rfr-browser-chrome-mock-url-radius: 9999px;
  --rfr-browser-chrome-mock-dot-close-bg: hsl(var(--primary-foreground) / 0.5);
  --rfr-browser-chrome-mock-dot-minimize-bg: hsl(var(--primary-foreground) / 0.5);
  --rfr-browser-chrome-mock-dot-zoom-bg: hsl(var(--primary-foreground) / 0.5);
}`

export default function BrowserChromeMockPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Browser Chrome Mock</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A browser window around a screenshot, a demo or any other content, with an address and, if you want, a
          status.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A page in its window</h2>
        <p className="text-sm text-muted-foreground">The buttons and the address are only for show; the page inside works as usual.</p>
        <BrowserChromeMockExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Live and recording</h2>
        <p className="text-sm text-muted-foreground">
          The dot of a recording pulses, and stands still for someone who asked for less motion.
        </p>
        <BrowserChromeMockExamples section="status" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The frame, the bar, the three dots, the address and the status are custom properties. Each one left out
          follows the theme; <code className="text-xs bg-muted px-1 rounded-sm">browserChromeMockTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={browserChromeMockProps} />
      </section>
    </div>
  )
}
