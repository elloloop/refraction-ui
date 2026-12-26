import { CodeEditorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const codeEditorProps = [
  { name: 'value', type: 'string', description: 'The code. Without it the editor keeps its own.' },
  {
    name: 'defaultValue',
    type: 'string',
    default: "''",
    description: 'The code at the start, for an editor that keeps its own. In Astro, `value` is this.',
  },
  { name: 'onChange', type: '(value: string) => void', description: 'Called with the whole code when it changes.' },
  {
    name: 'language',
    type: 'string',
    default: "'plaintext'",
    description: 'The language named in the header, such as `ts` or `python`. The code itself stays plain text.',
  },
  { name: 'placeholder', type: 'string', description: 'Shown while there is no code.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'The size of the code.' },
  { name: 'readOnly', type: 'boolean', default: 'false', description: 'The code can be read and copied, not changed.' },
  {
    name: 'theme',
    type: "'light' | 'dark'",
    default: "'light'",
    description:
      '`light` draws in the palette of the page. `dark` draws in the dark palette of your theme, whatever the page uses.',
  },
  {
    name: 'actions',
    type: 'Array<{ label: string; onClick: () => void }>',
    description:
      'Buttons in the header. In Astro each one has only a `label`, and a press sends `rfr-code-editor-action` with it.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Code editor - ' and the language",
    description: 'What a screen reader calls the code.',
  },
  { name: 'className', type: 'string', description: 'Classes for the outer element.' },
]

const usageCode = `import { useState } from 'react'
import { CodeEditor } from '@refraction-ui/react'

export function QueryEditor({ run }: { run: (query: string) => void }) {
  const [query, setQuery] = useState('SELECT name FROM customers;')

  return (
    <CodeEditor
      language="sql"
      value={query}
      onChange={setQuery}
      actions={[{ label: 'Run', onClick: () => run(query) }]}
    />
  )
}`

const astroCode = `---
import { CodeEditor } from '@refraction-ui/astro'
---

<CodeEditor id="query" language="sql" value="SELECT name FROM customers;" actions={[{ label: 'Run' }]} />

<script>
  const editor = document.getElementById('query')!
  let query = 'SELECT name FROM customers;'

  editor.addEventListener('rfr-code-editor-change', (event) => {
    query = (event as CustomEvent).detail.value
  })
  editor.addEventListener('rfr-code-editor-action', (event) => {
    // detail.label is the button that was pressed.
    if ((event as CustomEvent).detail.label === 'Run') console.log(query)
  })
</script>`

const brandCode = `/* On :root for every code editor, or on any element around one. */
:root {
  --rfr-code-editor-radius: 1rem;
  --rfr-code-editor-header-bg: transparent;
  --rfr-code-editor-header-height: 2.75rem;
  --rfr-code-editor-height: 20rem;
  --rfr-code-editor-font-family: 'JetBrains Mono', monospace;
  --rfr-code-editor-line-height: 1.75;
}`

export default function CodeEditorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Code Editor</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          A field for code: plain text in a monospaced type, with the language and your actions above it. For a query, a
          template or a few lines of settings.
        </p>
      </div>

      <section className="space-y-4">
        <CodeEditorExamples section="main" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Empty</h2>
        <p className="text-sm text-muted-foreground">
          A <code className="rounded-sm bg-muted px-1 text-xs">placeholder</code> says what belongs there until something
          is typed.
        </p>
        <CodeEditorExamples section="empty" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keyboard</h2>
        <p className="text-sm text-muted-foreground">
          Tab indents by two spaces. Shift and Tab goes back to what is before the editor. Escape and then Tab goes on to
          what is after it, so nobody is caught in the code.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Read-only</h2>
        <p className="text-sm text-muted-foreground">The code can be selected and copied, not changed.</p>
        <CodeEditorExamples section="readonly" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Dark on any page</h2>
        <p className="text-sm text-muted-foreground">
          The editor follows the page into light and dark. With{' '}
          <code className="rounded-sm bg-muted px-1 text-xs">theme=&quot;dark&quot;</code> it takes the dark palette of
          your theme everywhere.
        </p>
        <CodeEditorExamples section="themes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour and size is a custom property. Each one left out follows the theme;{' '}
          <code className="rounded-sm bg-muted px-1 text-xs">codeEditorTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={codeEditorProps} />
      </section>
    </div>
  )
}
