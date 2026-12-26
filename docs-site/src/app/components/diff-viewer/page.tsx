import { DiffViewerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const diffViewerProps = [
  {
    name: 'files',
    type: 'DiffFile[]',
    description:
      'The files that changed. Each has a `path`, a `status` (`added`, `modified`, `deleted` or `renamed`), its `additions` and `deletions`, an `oldPath` if it was renamed, and its texts as `original` and `modified`.',
  },
  {
    name: 'activeFileIndex',
    type: 'number',
    default: '0',
    description: 'The chosen file. Without it the viewer starts at the first one.',
  },
  {
    name: 'onFileSelect',
    type: '(index: number) => void',
    description: 'Called when someone chooses a file. In Astro, listen for the event `rfr-diff-viewer-file-select`.',
  },
  {
    name: 'original',
    type: 'string',
    description: 'The text before the change. Without it, the `original` of the chosen file.',
  },
  {
    name: 'modified',
    type: 'string',
    description: 'The text after the change. Without it, the `modified` of the chosen file.',
  },
  {
    name: 'language',
    type: 'string',
    description: 'What the code is written in, such as `typescript`. Without it, the name of the file decides.',
  },
  {
    name: 'viewMode',
    type: "'side-by-side' | 'inline'",
    default: "'side-by-side'",
    description: 'Two columns, or one. In React, two become one where the code has less than 560px.',
  },
  {
    name: 'onViewModeChange',
    type: '(mode: DiffViewMode) => void',
    description: 'Called when someone presses `v`, which changes between two columns and one. React only.',
  },
  {
    name: 'theme',
    type: "'light' | 'dark'",
    default: "'dark'",
    description: '`light` follows the page, into dark as well. `dark` is always dark.',
  },
  {
    name: 'monacoTheme',
    type: 'string',
    description:
      'Name of a Monaco theme for the code, such as `vs-dark`. Without it the code has the colors of the viewer. React only.',
  },
  {
    name: 'showSidebar',
    type: 'boolean',
    default: 'true',
    description: 'Shows the list of files.',
  },
  {
    name: 'sidebarWidth',
    type: 'number',
    default: '220',
    description: 'Width of that list, in pixels.',
  },
  {
    name: 'showTabs',
    type: 'boolean',
    default: 'true',
    description: 'Shows the files as tabs above the code.',
  },
  {
    name: 'showStatusBar',
    type: 'boolean',
    default: 'true',
    description:
      'Shows the bar below the code, with the lines added and deleted in all files. It is left out while there is nothing to say in it.',
  },
  {
    name: 'statusBarTitle',
    type: 'string',
    description: 'First in that bar, such as the name of a branch.',
  },
  {
    name: 'statusBarStatus',
    type: 'string',
    description: 'Further along in it, such as `2 comments`.',
  },
  {
    name: 'editorOptions',
    type: 'Record<string, unknown>',
    description: 'Options of the Monaco diff editor, over those the viewer sets. React only.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of your own on the viewer.',
  },
]

const brandCode = `/* On :root for every diff viewer, or on any element around one. */
:root {
  --rfr-diff-viewer-radius: 0.75rem;
  --rfr-diff-viewer-sidebar-bg: hsl(var(--primary-soft));
  --rfr-diff-viewer-indicator: hsl(var(--foreground));
  --rfr-diff-viewer-code-font-size: 0.875rem;
  --rfr-diff-viewer-added-bg: hsl(var(--info) / 0.1);
  --rfr-diff-viewer-deleted-bg: hsl(var(--warning) / 0.12);
  --rfr-diff-viewer-syntax-keyword: hsl(var(--foreground));
  --rfr-diff-viewer-syntax-string: hsl(var(--info-text));
}`

const usageCode = `import { DiffViewer, type DiffFile } from '@refraction-ui/react'

const files: DiffFile[] = [
  {
    path: 'src/greet.ts',
    status: 'modified',
    additions: 1,
    deletions: 1,
    original: 'export const greet = (name) => name',
    modified: 'export const greet = (name: string) => name',
  },
]

export function Changes() {
  return (
    <div style={{ height: 360 }}>
      <DiffViewer files={files} theme="light" statusBarTitle="typed-greeting" />
    </div>
  )
}`

const astroCode = `---
import { DiffViewer } from '@refraction-ui/astro'

const files = [{ path: 'src/greet.ts', status: 'modified', additions: 1, deletions: 1 }]
const before = 'export const greet = (name) => name'
const after = 'export const greet = (name: string) => name'
---

<div style="height: 360px">
  <DiffViewer
    files={files}
    original={before}
    modified={after}
    theme="light"
    statusBarTitle="typed-greeting"
  />
</div>`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

export default function DiffViewerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Diff Viewer</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          What changed in a set of files: a list of them, and the code of the one you choose, before and
          after.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <DiffViewerExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
        <p className="text-sm text-muted-foreground">
          In React the code is drawn by Monaco, the editor of VS Code. It is not in the package: the browser
          loads it from jsDelivr when a viewer is first shown, unless the page already has it
          as <Code>window.monaco</Code>. The Astro one draws the code on the server.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The viewer fills its parent, so give the parent a height. Each file brings its two texts. To load
          them only when a file is chosen, listen to <Code>onFileSelect</Code> and pass <Code>original</Code>{' '}
          and <Code>modified</Code> to the viewer itself. The Astro one draws the file it starts with, so there
          the page has to be drawn again for another.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In one column</h2>
        <p className="text-sm text-muted-foreground">
          <Code>viewMode=&quot;inline&quot;</Code> puts what was deleted above what was added. The list, the tabs
          and the bar below can each be left out; here the list is.
        </p>
        <DiffViewerExamples section="inline" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Light and dark</h2>
        <p className="text-sm text-muted-foreground">
          The viewer is dark by default, on any page. With <Code>theme=&quot;light&quot;</Code>, as on this page,
          it follows the page into light and dark, its code included. Monaco has one theme for all the editors
          of a page, so viewers shown together need the same one.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every color, those of the syntax included, and every size is a custom property. Each one left out
          follows the theme; <Code>diffViewerTokens</Code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={diffViewerProps} />
      </section>
    </div>
  )
}
