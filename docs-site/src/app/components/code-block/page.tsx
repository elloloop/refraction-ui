import { CodeBlockExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const blockProps = [
  {
    name: 'code',
    type: 'string',
    description: 'The code. The block draws it with its header and its colours. Leave it out to put the parts together yourself.',
  },
  {
    name: 'language',
    type: 'string',
    description:
      'Colours the code, and stands at the start of the header. The common languages are known by their names and by the endings of their files.',
  },
  {
    name: 'header',
    type: 'ReactNode',
    description: 'Stands in the header in place of the language, such as the name of a file. A slot in Astro.',
  },
  {
    name: 'showCopyButton',
    type: 'boolean',
    default: 'true',
    description: 'Whether a button in the header copies the code.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: 'language, else "Code"',
    description: 'What a screen reader calls the code when it takes the focus, to be scrolled with the arrow keys.',
  },
]

const partProps = [
  {
    name: 'CodeBlock',
    type: 'HTMLAttributes<HTMLDivElement>',
    description: 'The frame. `className="dark"` keeps it dark on a light page.',
  },
  {
    name: 'CodeBlockHeader',
    type: 'HTMLAttributes<HTMLDivElement>',
    description: 'The line above the code. Its first child stands at the start and its last at the end.',
  },
  {
    name: 'CodeBlockContent',
    type: 'HTMLAttributes<HTMLPreElement>',
    description:
      'The `pre` that holds the code. It is a tab stop while its lines are longer than it, so that the arrow keys scroll them; `tabIndex={undefined}` takes that away. It runs from left to right on every page.',
  },
]

const usageCode = `import { CodeBlock } from '@refraction-ui/react'

const code = \`function greet(name) {
  return 'Hello, ' + name
}\`

export function Greeting() {
  return <CodeBlock code={code} language="JavaScript" />
}`

const astroCode = `---
import { CodeBlock } from '@refraction-ui/astro'

const code = \`function greet(name) {
  return 'Hello, ' + name
}\`
---

<CodeBlock code={code} language="JavaScript" />`

const nameCode = `<CodeBlock code={code} language="JavaScript" header="greet.js" />`

const partsCode = `import { codeToHtml, createCssVariablesTheme } from 'shiki'

// Prism and highlight.js need nothing: their class names have a colour.
// Shiki has a theme that takes the colours from the block.
const html = await codeToHtml(code, {
  lang: 'sql',
  theme: createCssVariablesTheme({ variablePrefix: '--shiki-' }),
  structure: 'inline',
})

<CodeBlock>
  <CodeBlockHeader>
    <span>orders.sql</span>
    <span>4 lines</span>
  </CodeBlockHeader>
  <CodeBlockContent>
    <code dangerouslySetInnerHTML={{ __html: html }} />
  </CodeBlockContent>
</CodeBlock>`

const brandCode = `/* On :root for every code block, or on any element around one. */
:root {
  --rfr-code-block-radius: 1rem;
  --rfr-code-block-bg: hsl(var(--card));
  --rfr-code-block-header-bg: hsl(var(--muted));
  --rfr-code-block-font-size: 0.8125rem;
  --rfr-code-block-syntax-keyword: hsl(var(--foreground));
  --rfr-code-block-syntax-string: hsl(var(--info-text));
}`

export default function CodeBlockPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Code Block</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows code in a frame that follows your theme: its language above with a button that copies it, the colours of
          its syntax, and long lines that scroll inside it rather than widen the page.
        </p>
      </div>

      <section className="space-y-4">
        <CodeBlockExamples section="syntax" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The name of a file</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">header</code> stands in place of the language, which still
          colours the code.
        </p>
        <CodeBlockExamples section="name" />
        <CodeBlock code={nameCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Without a header</h2>
        <p className="text-sm text-muted-foreground">
          A command or a few lines need no name. Without a language, a header and a copy button the code stands alone.
        </p>
        <CodeBlockExamples section="bare" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A highlighter of your own</h2>
        <p className="text-sm text-muted-foreground">
          The block reads the common languages itself. For any other, put its parts together: what Prism, highlight.js or
          Shiki writes takes the colours of your theme, readable in light and dark.
        </p>
        <CodeBlockExamples section="parts" />
        <CodeBlock code={partsCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Dark on any page</h2>
        <p className="text-sm text-muted-foreground">
          The block follows the page into light and dark.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">className=&quot;dark&quot;</code> gives it the dark palette
          of your theme everywhere.
        </p>
        <CodeBlockExamples section="dark" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, the syntax included, and every size is a custom property. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">codeBlockTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={blockProps} />
        <h3 className="text-base font-semibold text-foreground">Parts</h3>
        <p className="text-sm text-muted-foreground">
          Each part takes what its element takes, <code className="text-xs bg-muted px-1 rounded-sm">className</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">ref</code> included.
        </p>
        <PropsTable props={partProps} />
      </section>
    </div>
  )
}
