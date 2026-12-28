import { MarkdownRendererExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'
const markdownProps = [
  { name: 'content', type: 'string', description: 'The Markdown, with the tables, tasks and struck text that GitHub adds to it. HTML in it is shown as it was written.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'Size of the text and of everything set by it.' },
  { name: 'linkResolver', type: '(url: string) => string', description: 'Changes the address of each link, for example to a page of your own site.' },
  { name: 'headingIds', type: 'boolean', default: 'false', description: 'Gives each heading an id made of its text, `what-to-pack` for “What to pack”, so that links can lead to it. For one document on a page: two with the same headings would have the same ids.' },
  { name: 'lineBreaks', type: 'boolean', default: 'false', description: 'Starts a new line for each one in the text, as in a chat message. Without it, lines that follow each other are one paragraph.' },
  { name: 'images', type: 'boolean', default: 'true', description: 'Whether pictures are shown. Else each is a link of its description, and nothing is loaded from an address that somebody else wrote.' },
  { name: 'allowImage', type: '(url: string) => boolean', description: 'Says which pictures are shown, by their address as it was written. Any other is a link of its description, and is not loaded.' },
  { name: 'components', type: 'Record<string, ComponentDef>', description: 'Patterns to look for in the text, each `{ type, pattern, props }`. What they match is listed by `createMarkdownRenderer(…).components`; the page still shows the text itself.' },
  { name: 'emojiArtwork', type: 'boolean', default: 'false', description: 'Draws emoji as pictures, the same on every device. Emoji in code stay as characters.' },
  { name: 'twemojiBaseUrl', type: 'string', default: 'a public CDN', description: 'The folder the emoji pictures come from, when you serve them yourself.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes. Every other attribute of a `div` is passed on too.' },
]
const usageCode = `import { MarkdownRenderer } from '@refraction-ui/react'

export function Article({ markdown }: { markdown: string }) {
  return <MarkdownRenderer content={markdown} />
}`
const astroCode = `---
import { MarkdownRenderer } from '@refraction-ui/astro'

const markdown = \`## What to pack

- A **warm layer**
- A book you can finish in [one night](/books)\`
---

<MarkdownRenderer content={markdown} />`
const contentsCode = `const article = useRef<HTMLDivElement>(null)

<div ref={article}>
  <MarkdownRenderer content={markdown} headingIds />
</div>
<TableOfContents containerRef={article} />`
const brandCode = `/* On :root for every document, or on any element around one. */
:root {
  --rfr-markdown-renderer-heading-font-weight: 500;
  --rfr-markdown-renderer-link: hsl(var(--foreground));
  --rfr-markdown-renderer-quote-border: hsl(var(--primary));
  --rfr-markdown-renderer-code-block-bg: hsl(var(--card));
  --rfr-markdown-renderer-syntax-keyword: hsl(var(--info-text));
}`
export default function MarkdownRendererPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Markdown Renderer</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Turns Markdown into a page that is easy to read, in the type and colours of your theme.
          HTML in the text is shown as it was written, never run.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">Headings, bold and italic text, links, lists in one another, tasks, quotes, tables, rules, pictures and code.</p>
        <MarkdownRendererExamples section="basic" />
      </section>
      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4"><h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2><CodeBlock frameworks={{ react: usageCode, astro: astroCode }} /></section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">size</code> sets the text and everything measured by it:{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">sm</code> for a message or a side panel,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">lg</code> for a long read.
        </p>
        <MarkdownRendererExamples section="sizes" />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Links to headings</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">headingIds</code> each heading has an address, for a
          link in the text or a table of contents beside it.
        </p>
        <CodeBlock code={contentsCode} language="tsx" />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Text from other people</h2>
        <p className="text-sm text-muted-foreground">
          A message is typed line by line, so give it{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">lineBreaks</code>. A picture in it is loaded from wherever
          its writer says; <code className="text-xs bg-muted px-1 rounded-sm">images={'{false}'}</code> makes it a link
          that the reader may open.
        </p>
        <MarkdownRendererExamples section="message" />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Emoji artwork</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">emojiArtwork</code>, emoji are drawn as pictures, so
          they look the same on every device. The characters stay underneath: they can be selected and copied, and code
          keeps them as they were written.
        </p>
        <MarkdownRendererExamples section="unicode" />
      </section>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, weight and corner is a custom property. Each one left out follows the theme, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">markdownRendererTokens</code> lists them all. The{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">syntax</code> colours paint blocks of code in the
          common languages, which are named after the marks that open the block.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>
      <section className="space-y-4"><h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2><PropsTable props={markdownProps} /></section>
    </div>
  )
}
