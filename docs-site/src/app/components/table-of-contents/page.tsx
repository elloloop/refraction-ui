import { TableOfContentsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const tableOfContentsProps = [
  {
    name: 'items',
    type: '{ id: string; text: string; level?: number }[]',
    description:
      'The entries, for headings the page does not hold yet or that have other names here. Left out, the headings of the page are read. Entries that are given are in the page from the server on.',
  },
  {
    name: 'containerRef',
    type: 'React.RefObject<HTMLElement | null>',
    description:
      'Ref to the element whose headings are listed. Left out, it is the whole page. In Astro this is `container`, a CSS selector.',
  },
  {
    name: 'selectors',
    type: 'string',
    default: "'h2, h3, h4'",
    description: 'Which headings are listed, as a CSS selector.',
  },
  {
    name: 'activeId',
    type: 'string',
    description: 'The id of the entry to mark. Left out, it is the section being read.',
  },
  {
    name: 'onActiveIdChange',
    type: '(id: string) => void',
    description: 'Called with the id of the heading of the section being read, each time it changes.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the `<nav>`.',
  },
]

const usageCode = `import { useRef } from 'react'
import { TableOfContents } from '@refraction-ui/react'

export function Doc() {
  const containerRef = useRef<HTMLElement | null>(null)

  return (
    <div className="grid grid-cols-[1fr_12rem] gap-8">
      <article ref={containerRef}>
        <h2 id="introduction">Introduction</h2>
        <p>What it is, and when to use it.</p>
        <h2 id="getting-started">Getting started</h2>
        <h3 id="installation">Installation</h3>
        <p>Add the package to your dependencies.</p>
      </article>

      <TableOfContents containerRef={containerRef} selectors="h2, h3" />
    </div>
  )
}`

const astroUsageCode = `---
import { TableOfContents } from '@refraction-ui/astro'
---

<div class="grid grid-cols-[1fr_12rem] gap-8">
  <article id="doc">
    <h2 id="introduction">Introduction</h2>
    <p>What it is, and when to use it.</p>
    <h2 id="getting-started">Getting started</h2>
    <h3 id="installation">Installation</h3>
    <p>Add the package to your dependencies.</p>
  </article>

  <TableOfContents container="#doc" selectors="h2, h3" />
</div>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-table-of-contents-border-width: 2px;
  --rfr-table-of-contents-fg-current: hsl(var(--primary));
  --rfr-table-of-contents-font-weight-current: 600;
  --rfr-table-of-contents-indent: 0.75rem;
}`

export default function TableOfContentsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Table of Contents</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Lists the headings of an article as links beside it, and marks the section being read.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Beside an article</h2>
        <p className="text-sm text-muted-foreground">
          Scroll the article, down or back up. The mark is on the last heading above a line a fifth down the window or, as
          here, down the box that scrolls. At the end it is on the last section, however short that is.
        </p>
        <TableOfContentsExamples section="default" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Entries of your own</h2>
        <p className="text-sm text-muted-foreground">
          Give the entries as <code className="text-xs bg-muted px-1 rounded-sm">items</code>, and the one to mark as{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">activeId</code>, where your app knows them better than the
          page does.
        </p>
        <TableOfContentsExamples section="items" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The line, the colours and the text of the entries are custom properties. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded-sm">tableOfContentsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <p className="text-sm text-muted-foreground">
          Each heading needs an <code className="text-xs bg-muted px-1 rounded">id</code>, which its
          link leads to. Without any heading nothing is shown.
        </p>
        <PropsTable props={tableOfContentsProps} />
      </section>
    </div>
  )
}
