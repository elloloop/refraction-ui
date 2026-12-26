import { CodeBlockExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const partProps = [
  {
    name: 'CodeBlock',
    type: 'HTMLAttributes<HTMLDivElement>',
    description: 'The frame. `className="dark"` keeps it dark on a light page.',
  },
  {
    name: 'CodeBlockHeader',
    type: 'HTMLAttributes<HTMLDivElement>',
    description: 'The line above the code. Its first child stands at the start and its last at the end. Leave it out for a bare block.',
  },
  {
    name: 'CodeBlockContent',
    type: 'HTMLAttributes<HTMLPreElement>',
    description:
      'The `pre` that holds the code. It is a tab stop, so that the arrow keys scroll long lines; `tabIndex={undefined}` takes that away.',
  },
]

const usageCode = `import { CodeBlock, CodeBlockContent, CodeBlockHeader } from '@refraction-ui/react'

const code = \`function greet(name) {
  return 'Hello, ' + name
}\`

export function Greeting() {
  return (
    <CodeBlock>
      <CodeBlockHeader>
        <span>greet.js</span>
        <span>JavaScript</span>
      </CodeBlockHeader>
      <CodeBlockContent>{code}</CodeBlockContent>
    </CodeBlock>
  )
}`

const astroCode = `---
import { CodeBlock, CodeBlockContent, CodeBlockHeader } from '@refraction-ui/astro'

const code = \`function greet(name) {
  return 'Hello, ' + name
}\`
---

<CodeBlock>
  <CodeBlockHeader>
    <span>greet.js</span>
    <span>JavaScript</span>
  </CodeBlockHeader>
  <CodeBlockContent>{code}</CodeBlockContent>
</CodeBlock>`

const syntaxCode = `import { codeToHtml, createCssVariablesTheme } from 'shiki'

// Prism and highlight.js need nothing: their class names have a colour.
// Shiki has a theme that takes the colours from the block.
const html = await codeToHtml(code, {
  lang: 'js',
  theme: createCssVariablesTheme({ variablePrefix: '--shiki-' }),
  structure: 'inline',
})

<CodeBlockContent>
  <code dangerouslySetInnerHTML={{ __html: html }} />
</CodeBlockContent>`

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
          Shows code in a frame that follows your theme: its name and language above, and long lines that scroll inside it
          rather than widen the page.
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Syntax colours</h2>
        <p className="text-sm text-muted-foreground">
          The block does not read the code itself. What a highlighter puts into it takes the colours of your theme,
          readable in light and dark.
        </p>
        <CodeBlock code={syntaxCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Without a header</h2>
        <p className="text-sm text-muted-foreground">
          A command or a few lines need no name. Leave the{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">CodeBlockHeader</code> out.
        </p>
        <CodeBlockExamples section="bare" />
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
        <p className="text-sm text-muted-foreground">
          Each part takes what its element takes, <code className="text-xs bg-muted px-1 rounded-sm">className</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">ref</code> included.
        </p>
        <PropsTable props={partProps} />
      </section>
    </div>
  )
}
