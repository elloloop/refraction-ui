import { EditorStatusBarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const editorStatusBarProps = [
  {
    name: 'line',
    type: 'number',
    description: 'The line of the cursor, from 1. With `col` it gives `Ln 5, Col 13`, on the left.',
  },
  {
    name: 'col',
    type: 'number',
    description: 'The column of the cursor, from 1. It needs `line`.',
  },
  {
    name: 'indentation',
    type: 'string',
    description: 'How the code is indented, such as `Spaces: 4`. On the left.',
  },
  {
    name: 'language',
    type: 'string',
    description: 'What the code is written in, such as `Python 3.14`. On the right, as are the next three.',
  },
  {
    name: 'encoding',
    type: 'string',
    description: 'How the file is encoded, such as `UTF-8`.',
  },
  {
    name: 'eol',
    type: 'string',
    description: 'How its lines end, such as `LF` or `CRLF`.',
  },
  {
    name: 'status',
    type: 'string',
    description: 'Whether it is saved, such as `Saved`.',
  },
  {
    name: 'segments',
    type: 'StatusSegment[]',
    description: 'What the bar holds, in place of all the props above.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of your own on the bar.',
  },
]

const segmentProps = [
  {
    name: 'id',
    type: 'string',
    description: 'A name of its own in this bar.',
  },
  {
    name: 'label',
    type: 'string',
    description: 'What it says.',
  },
  {
    name: 'align',
    type: "'left' | 'right'",
    default: "'left'",
    description: 'The end of the bar it stands at.',
  },
  {
    name: 'tone',
    type: "'default' | 'muted' | 'accent'",
    default: "'default'",
    description: 'How much it stands out.',
  },
  {
    name: 'quiet',
    type: 'boolean',
    default: 'false',
    description: 'Whether a screen reader leaves out its changes, for one that changes with every key.',
  },
]

const usageCode = `import { EditorStatusBar } from '@refraction-ui/react'

interface EditorFooterProps {
  cursor: { line: number; col: number }
  saved: boolean
}

export function EditorFooter({ cursor, saved }: EditorFooterProps) {
  return (
    <EditorStatusBar
      line={cursor.line}
      col={cursor.col}
      indentation="Spaces: 4"
      language="Python 3.14"
      encoding="UTF-8"
      eol="LF"
      status={saved ? 'Saved' : 'Not saved'}
    />
  )
}`

const usageAstroCode = `---
import { EditorStatusBar } from '@refraction-ui/astro'
---

<EditorStatusBar
  line={1}
  col={1}
  indentation="Spaces: 4"
  language="Python 3.14"
  encoding="UTF-8"
  eol="LF"
/>`

const segmentsCode = `import { EditorStatusBar } from '@refraction-ui/react'

export function EditorFooter() {
  return (
    <EditorStatusBar
      segments={[
        { id: 'branch', label: 'main', tone: 'accent' },
        { id: 'problems', label: '0 errors, 2 warnings' },
        { id: 'language', label: 'TypeScript', align: 'right' },
        { id: 'formatter', label: 'Prettier', align: 'right', tone: 'muted' },
      ]}
    />
  )
}`

const segmentsAstroCode = `---
import { EditorStatusBar } from '@refraction-ui/astro'
---

<EditorStatusBar
  segments={[
    { id: 'branch', label: 'main', tone: 'accent' },
    { id: 'problems', label: '0 errors, 2 warnings' },
    { id: 'language', label: 'TypeScript', align: 'right' },
    { id: 'formatter', label: 'Prettier', align: 'right', tone: 'muted' },
  ]}
/>`

const brandCode = `/* On :root for every status bar, or on any element around one. */
:root {
  --rfr-editor-status-bar-bg: hsl(var(--primary));
  --rfr-editor-status-bar-border: transparent;
  --rfr-editor-status-bar-height: 2rem;
  --rfr-editor-status-bar-segment-fg: hsl(var(--primary-foreground));
  --rfr-editor-status-bar-segment-muted-fg: hsl(var(--primary-foreground));
  --rfr-editor-status-bar-segment-accent-fg: hsl(var(--primary-foreground));
}`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

export default function EditorStatusBarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Editor Status Bar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The thin bar below an editor: where the cursor is, what the file is written in, and whether it is
          saved.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Move the cursor or change the code, and the bar follows.
        </p>
        <EditorStatusBarExamples section="live" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Give it what your editor knows. What you leave out is not shown, and where there is no room for
          everything, whole parts give way, the last ones on the right first.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: usageAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Segments of your own</h2>
        <p className="text-sm text-muted-foreground">
          With <Code>segments</Code> you say yourself what the bar holds. Each one stands at an end of the bar
          and has one of three tones.
        </p>
        <EditorStatusBarExamples section="segments" />
        <CodeBlock frameworks={{ react: segmentsCode, astro: segmentsAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          A brand sets any of these custom properties, for the whole app or on one element. Each one left out
          follows the theme; <Code>editorStatusBarTokens</Code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          A screen reader says what changes in the bar, such as that the file is saved. Where the cursor is it
          leaves out: that changes with every key. Give a segment of your own that does the same{' '}
          <Code>quiet</Code>. With <Code>aria-live=&quot;off&quot;</Code> the whole bar is only read when
          somebody goes to it.
        </p>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={editorStatusBarProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A segment</h2>
        <PropsTable props={segmentProps} />
      </section>
    </div>
  )
}
