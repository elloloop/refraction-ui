import { RichEditorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const richEditorProps = [
  { name: 'value', type: 'string', description: 'The text as HTML, when you keep it yourself. It is put in as it is, so clean what other people wrote.' },
  { name: 'defaultValue', type: 'string', default: "''", description: 'The text as HTML it starts with, when the editor keeps it. The same holds for it. Astro has this one alone.' },
  { name: 'onValueChange', type: '(html: string) => void', description: 'Called with the HTML each time the text or its formats change. In Astro, listen for `rfr:editor:change`.' },
  { name: 'placeholder', type: 'string', default: "'Start typing...'", description: 'Shown while there is no text.' },
  { name: 'readOnly', type: 'boolean', default: 'false', description: 'The text can be read and copied, not changed. There is no toolbar.' },
  { name: 'maxLength', type: 'number', description: 'The most characters it takes.' },
  { name: 'showToolbar', type: 'boolean', default: 'true', description: 'The row of formatting buttons.' },
  { name: 'showCount', type: 'boolean', default: 'false', description: 'Characters and words, below the text.' },
  { name: 'name', type: 'string', description: 'Sends the HTML with a form, under this name.' },
  { name: 'aria-label', type: 'string', default: "'Rich text'", description: 'What the text is called for a screen reader. `aria-labelledby` works too.' },
]

const usageCode = `import { useState } from 'react'
import { RichEditor } from '@refraction-ui/react'

export function Notes() {
  const [notes, setNotes] = useState('<p>Call the <em>florist</em> before noon.</p>')
  return <RichEditor aria-label="Notes" value={notes} onValueChange={setNotes} showCount />
}`

const astroCode = `---
import { RichEditor } from '@refraction-ui/astro'
---

<RichEditor id="notes" name="notes" placeholder="Write your notes" showCount />

<script>
  document.querySelector('#notes')?.addEventListener('rfr:editor:change', (event) => {
    console.log(event.detail.html, event.detail.text)
  })
</script>`

const coreCode = `import { createEditor } from '@refraction-ui/react'

const editor = createEditor({
  initialContent: 'Hello **world**',
  onUpdate: () => console.log(editor.getMarkdown()),
})

editor.insertText('Dear all, ')
editor.changeBlockType('heading', { level: 2 })
editor.undo()
editor.getHTML()`

const brandCode = `/* Once for the whole app, or on any element around some editors. */
:root {
  --rfr-rich-editor-bg: hsl(var(--muted));
  --rfr-rich-editor-toolbar-bg: hsl(var(--background));
  --rfr-rich-editor-radius: 1.25rem;
  --rfr-rich-editor-padding-x: 1.25rem;
  --rfr-rich-editor-font-size: 1rem;
  --rfr-rich-editor-action-radius: 9999px;
  --rfr-rich-editor-shadow: none;
}`

export default function RichEditorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Rich Editor</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A text editor with a formatting toolbar, and the headless engine to draw one of your own.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Select some words and press a button, or use the keys: ⌘B or Ctrl+B makes them bold. The button of a format is on while
          the caret stands in it. Link opens a row for the address.
        </p>
        <RichEditorExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keep the text yourself</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded">value</code> the editor shows what you give it, and{' '}
          <code className="text-xs bg-muted px-1 rounded">onValueChange</code> brings each change as HTML. With{' '}
          <code className="text-xs bg-muted px-1 rounded">defaultValue</code> it keeps the text itself.
        </p>
        <RichEditorExamples section="value" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Read only</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded">readOnly</code> there is no toolbar. The text can be read and
          copied, not changed.
        </p>
        <RichEditorExamples section="readOnly" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Draw your own</h2>
        <p className="text-sm text-muted-foreground">
          The engine holds the document, the selection and the history, and reads and writes Markdown and HTML. It draws nothing:
          pass it what people type and show what it gives back.
        </p>
        <CodeBlock code={coreCode} language="ts" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, room, type, links and the buttons are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">richEditorTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={richEditorProps} />
      </section>
    </div>
  )
}
