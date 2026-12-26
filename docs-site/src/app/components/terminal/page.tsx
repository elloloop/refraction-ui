import { TerminalExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const terminalProps = [
  {
    name: 'lines',
    type: 'TerminalLine[]',
    description:
      'The lines, in order. Each has a `text` and a `kind`: `command`, `stdout`, `stderr`, `info` or `success`. Give each an `id` too if lines are ever taken away at the start.',
  },
  {
    name: 'promptSymbol',
    type: 'string',
    default: "'$'",
    description: 'What stands before a `command`. Copying the lines leaves it out.',
  },
  {
    name: 'maxHeight',
    type: "'sm' | 'md' | 'lg' | 'none'",
    default: "'md'",
    description: 'How tall it grows before its lines scroll: 12, 20 or 32rem, or without end.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Terminal output'",
    description: 'What a screen reader calls it, such as `Run output`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the container.',
  },
]

const usageCode = `import { Terminal, type TerminalLine } from '@refraction-ui/react'

const lines: TerminalLine[] = [
  { kind: 'command', text: 'pnpm build' },
  { kind: 'stdout', text: 'Reading 214 files' },
  { kind: 'success', text: 'Built 12 pages' },
  { kind: 'info', text: 'Done in 2.4 s' },
]

export function BuildOutput() {
  return <Terminal lines={lines} aria-label="Output of the build" />
}`

const astroCode = `---
import { Terminal } from '@refraction-ui/astro'
---

<Terminal
  aria-label="Output of the build"
  lines={[
    { kind: 'command', text: 'pnpm build' },
    { kind: 'stdout', text: 'Reading 214 files' },
    { kind: 'success', text: 'Built 12 pages' },
    { kind: 'info', text: 'Done in 2.4 s' },
  ]}
/>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-terminal-bg: hsl(var(--foreground));
  --rfr-terminal-fg: hsl(var(--background));
  --rfr-terminal-command: hsl(var(--background));
  --rfr-terminal-prompt: hsl(var(--primary));
  --rfr-terminal-radius: 0.25rem;
  --rfr-terminal-font-size: 0.8125rem;
}`

export default function TerminalPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Terminal</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows what a program printed: its commands, its output, its errors and how it ended. It is
          for reading only, and screen readers announce new lines as they come.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A run</h2>
        <p className="text-sm text-muted-foreground">
          Every line has a kind, and its look comes from that. A{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">command</code> gets the prompt before it, which is
          left out when the lines are copied.
        </p>
        <TerminalExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Errors</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">stderr</code> takes the theme&apos;s colour for
          errors, <code className="text-xs bg-muted px-1 rounded-sm">info</code> stays quiet.
        </p>
        <TerminalExamples section="error" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Several commands, another prompt</h2>
        <p className="text-sm text-muted-foreground">
          Each further command stands a little apart from the lines above it.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">promptSymbol</code> is the prompt of your shell.
        </p>
        <TerminalExamples section="mixed" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Long output</h2>
        <p className="text-sm text-muted-foreground">
          Taller than its <code className="text-xs bg-muted px-1 rounded-sm">maxHeight</code> the lines scroll, with
          the arrow keys too. Here it is{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">sm</code>.
        </p>
        <TerminalExamples section="long" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Always dark</h2>
        <p className="text-sm text-muted-foreground">
          The class <code className="text-xs bg-muted px-1 rounded-sm">dark</code> gives it the colours of the dark
          theme on a light page as well.
        </p>
        <TerminalExamples section="dark" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The surface, the type and the colour of each kind of line are custom properties. Each one left
          out follows the theme, and <code className="text-xs bg-muted px-1 rounded-sm">terminalTokens</code> lists
          them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={terminalProps} />
      </section>
    </div>
  )
}
