import { EditorTabsExample, EditorTabsKeys } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const editorTabsProps = [
  {
    name: 'tabs',
    type: 'EditorTabItem[]',
    description: 'The open files, in order.',
  },
  {
    name: 'activeId',
    type: 'string',
    description: 'The `id` of the tab that is open. In Astro, the one that is open at first.',
  },
  {
    name: 'onSelect',
    type: '(id: string) => void',
    description: 'Called when someone goes to a tab. In Astro, listen for the event `rfr-editor-tabs-select`.',
  },
  {
    name: 'onClose',
    type: '(id: string) => void',
    description:
      'Called when someone closes a tab, with its button or the Delete key. Without it no tab can be closed. In Astro the event is `rfr-editor-tabs-close`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of your own on the bar.',
  },
]

const tabProps = [
  {
    name: 'id',
    type: 'string',
    description: 'A name of its own on the page.',
  },
  {
    name: 'label',
    type: 'string',
    description: 'The name of the file.',
  },
  {
    name: 'icon',
    type: 'ReactNode',
    description: 'Before the name, in a box of 1rem; `--rfr-editor-tabs-icon-size` changes it.',
  },
  {
    name: 'dirty',
    type: 'boolean',
    default: 'false',
    description: 'A dot says that it has changes that are not saved.',
  },
  {
    name: 'closable',
    type: 'boolean',
    default: 'false',
    description: 'Whether it can be closed.',
  },
]

const usageCode = `import { useState } from 'react'
import { EditorTabs, type EditorTabItem } from '@refraction-ui/react'

interface OpenFile extends EditorTabItem {
  text: string
}

export function Editor({ files }: { files: OpenFile[] }) {
  const [open, setOpen] = useState(files)
  const [activeId, setActiveId] = useState(files[0].id)
  const file = open.find((each) => each.id === activeId)

  const close = (id: string) => {
    const index = open.findIndex((each) => each.id === id)
    const rest = open.filter((each) => each.id !== id)
    setOpen(rest)
    // Go on with the tab that takes its place.
    if (id === activeId) setActiveId((rest[index] ?? rest[index - 1])?.id ?? '')
  }

  return (
    <>
      <EditorTabs
        aria-label="Open files"
        tabs={open}
        activeId={activeId}
        onSelect={setActiveId}
        onClose={close}
      />
      {file && (
        <pre role="tabpanel" id={\`tabpanel-\${file.id}\`} aria-labelledby={\`tab-\${file.id}\`}>
          {file.text}
        </pre>
      )}
    </>
  )
}`

const astroCode = `---
import { EditorTabs } from '@refraction-ui/astro'

const files = [
  { id: 'cart', label: 'cart.py', closable: true, text: 'def total(cart): ...' },
  { id: 'notes', label: 'notes.md', closable: true, dirty: true, text: '# Shipping' },
]
---

<EditorTabs aria-label="Open files" tabs={files} activeId="cart" />

{files.map(({ id, text }) => (
  <pre role="tabpanel" id={\`tabpanel-\${id}\`} aria-labelledby={\`tab-\${id}\`} hidden={id !== 'cart'}>{text}</pre>
))}`

const brandCode = `/* On :root for all editor tabs, or on any element around them. */
:root {
  --rfr-editor-tabs-height: 2.75rem;
  --rfr-editor-tabs-tab-radius: 0.75rem;
  --rfr-editor-tabs-tab-line-active: hsl(var(--foreground));
  --rfr-editor-tabs-dot-bg: hsl(var(--primary));
}`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

export default function EditorTabsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Editor Tabs</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The files that are open in an editor, as tabs. A tab says when its file has changes that are not
          saved, and can be closed.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <EditorTabsExample />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          What stands below the tabs is yours. Give it the id <Code>tabpanel-</Code> and the id of its tab, so
          that a screen reader knows what the tab opens.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Changed and closable</h2>
        <p className="text-sm text-muted-foreground">
          A tab with <Code>dirty</Code> has a dot. With <Code>closable</Code> it has a close button too, which
          takes the place of the dot under the pointer; a touch screen shows both.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          A brand sets any of these custom properties, for the whole app or on one element. Each one left out
          follows the theme; <Code>editorTabsTokens</Code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With the keyboard</h2>
        <p className="text-sm text-muted-foreground">
          The Tab key stops at the tab that is open. From there, on a page from right to left with the two
          arrows the other way round:
        </p>
        <EditorTabsKeys />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={editorTabsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A tab</h2>
        <PropsTable props={tabProps} />
      </section>
    </div>
  )
}
