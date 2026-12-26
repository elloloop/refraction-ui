import { InlineEditorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const inlineEditorProps = [
  { name: 'value', type: 'string', description: 'Required. The text.' },
  {
    name: 'onSave',
    type: '(value: string) => void',
    description: 'Called with the new text when somebody presses Save. In Astro listen for `rfr-inline-editor-save`, which has it in `event.detail.value`.',
  },
  {
    name: 'onCancel',
    type: '() => void',
    description: 'Called when somebody presses Cancel. The text stays as it was. In Astro listen for `rfr-inline-editor-cancel`.',
  },
  {
    name: 'placeholder',
    type: 'string',
    default: "'Click to edit...'",
    description: 'Stands in for a text that is empty.',
  },
  {
    name: 'labels',
    type: 'Partial<InlineEditorLabels>',
    description: 'The words, for another language: `edit`, `toolbar`, `bold`, `heading`, `list`, `link`, `text`, `preview`, `cancel` and `save`. Those left out stay in English.',
  },
  { name: 'className', type: 'string', description: 'Classes for the frame.' },
]

const usageCode = `import { useState } from 'react'
import { InlineEditor } from '@refraction-ui/react'

export function Notes() {
  const [notes, setNotes] = useState('We meet in the lobby at noon and walk over together.')

  return <InlineEditor value={notes} onSave={setNotes} />
}`

const astroCode = `---
import { InlineEditor } from '@refraction-ui/astro'
---

<InlineEditor id="notes" value="We meet in the lobby at noon and walk over together." />

<script>
  document.getElementById('notes')?.addEventListener('rfr-inline-editor-save', (event) => {
    const { value } = (event as CustomEvent).detail
    fetch('/api/notes', { method: 'PUT', body: value })
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some editors. */
:root {
  --rfr-inline-editor-bg: hsl(var(--muted));
  --rfr-inline-editor-border: transparent;
  --rfr-inline-editor-border-hover: hsl(var(--foreground));
  --rfr-inline-editor-radius: 1.25rem;
  --rfr-inline-editor-padding-x: 1.25rem;
  --rfr-inline-editor-shadow: none;
}`

export default function InlineEditorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Inline Editor</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Text that turns into an editor when somebody clicks it, for notes and descriptions that are read far more often
          than they are changed.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Notes on an event</h2>
        <p className="text-sm text-muted-foreground">
          Click the text, or press Enter on it, and it opens with the keyboard already in it. Save keeps the change, Cancel
          drops it.
        </p>
        <InlineEditorExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">While editing</h2>
        <p className="text-sm text-muted-foreground">
          The text is on the left and how it will be shown on the right, one above the other where there is no room for both.
          The buttons above put in the marks for bold text, a heading, a list or a link. The editor keeps those marks as you
          typed them and does not turn them into formatting, so format the saved text yourself where you need it.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, room, type and shadow are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>inlineEditorTokens</code> lists them all. Cancel and Save follow the buttons of your app.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={inlineEditorProps} />
      </section>
    </div>
  )
}
