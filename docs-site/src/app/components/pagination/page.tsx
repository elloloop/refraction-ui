import { PaginationExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const paginationProps = [
  { name: 'page', type: 'number', description: 'The current page, from 1. Use it together with `onPageChange`.' },
  { name: 'defaultPage', type: 'number', default: '1', description: 'The page to start on when the component keeps the page itself.' },
  { name: 'totalPages', type: 'number', default: '1', description: 'How many pages there are. With 0, nothing is drawn.' },
  { name: 'siblingCount', type: 'number', default: '1', description: 'Page numbers shown on each side of the current page.' },
  { name: 'boundaryCount', type: 'number', default: '1', description: 'Page numbers always shown at the start and at the end.' },
  { name: 'showControls', type: 'boolean', default: 'true', description: 'Whether previous and next are shown.' },
  { name: 'previousLabel / nextLabel', type: 'React.ReactNode', default: "'Previous' / 'Next'", description: 'Text of the two controls, which also names them. `null` leaves the arrow alone, named "Previous page" or "Next page".' },
  { name: 'previousIcon / nextIcon', type: 'React.ReactNode', default: 'arrows', description: 'Your own arrows. In Astro these are slots.' },
  { name: 'ellipsisIcon', type: 'React.ReactNode', default: "'…'", description: 'What stands where pages are left out. In Astro this is a slot.' },
  { name: 'pageLabel', type: '(page: number) => string', default: "'Page 3'", description: 'What a screen reader calls a page number. In Astro this is a text with `{page}` for the number.' },
  { name: 'onPageChange', type: '(page: number) => void', description: 'Called with the page a person goes to.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Turns every control off, for example while a page loads.' },
  { name: 'children', type: 'React.ReactNode', description: 'Your own controls in place of the drawn ones.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes applied to the wrapper element.' },
]

const usageCode = `import { useState } from 'react'
import { Pagination } from '@refraction-ui/react'

export function MyPager() {
  const [page, setPage] = useState(1)

  return <Pagination page={page} totalPages={5} onPageChange={setPage} />
}`

const astroUsageCode = `---
import { Pagination } from '@refraction-ui/astro'

// The page number comes from the address, so this page is drawn on request.
export const prerender = false

const page = Number(Astro.url.searchParams.get('page') ?? 1)
---

<Pagination id="pages" page={page} totalPages={10} />

<script>
  document.querySelector('#pages')?.addEventListener('rfr-page-change', (event) => {
    location.search = \`?page=\${(event as CustomEvent).detail.page}\`
  })
</script>`

const updateCode = `document
  .querySelector('#results')
  ?.dispatchEvent(new CustomEvent('rfr-pagination-update', { detail: { page: 1, totalPages: 3 } }))`

const brandCode = `.round-pagination {
  --rfr-pagination-gap: 0.5rem;
  --rfr-pagination-height: 2rem;
  --rfr-pagination-current-bg: hsl(var(--foreground));
  --rfr-pagination-current-fg: hsl(var(--background));
  --rfr-button-radius: var(--radius-pill);
  --rfr-button-border: transparent;
}`

export default function PaginationPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Pagination</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Previous and next, the page numbers between them, and dots where pages are left out. Pass your own
          controls as children to replace the drawn ones.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          The current page is filled; previous and next switch off at the ends.
        </p>
        <PaginationExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Change it from a script</h2>
        <p className="text-sm text-muted-foreground">
          In React, change the props. In Astro, a pagination that keeps its own page takes{' '}
          <code className="text-xs bg-muted px-1 rounded">rfr-pagination-update</code>, for example when a filter leaves
          fewer pages.
        </p>
        <CodeBlock code={updateCode} language="ts" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Truncated range</h2>
        <p className="text-sm text-muted-foreground">
          With many pages the first, the last and the neighbours of the current one stay; dots stand for the rest.{' '}
          <code className="text-xs bg-muted px-1 rounded">siblingCount</code> says how many neighbours, and{' '}
          <code className="text-xs bg-muted px-1 rounded">boundaryCount</code> how many stay at each end.
        </p>
        <PaginationExamples section="range" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Previous and next</h2>
        <p className="text-sm text-muted-foreground">
          Give them other words, leave the arrow alone, or leave both out.
        </p>
        <PaginationExamples section="controls" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">disabled</code> switches every control off, for example
          while the next page loads. The current page stays marked.
        </p>
        <PaginationExamples section="disabled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The controls are outline buttons, so a brand that sets its buttons has set its pagination too. Sizes and
          the current page have custom properties of their own, which{' '}
          <code className="text-xs bg-muted px-1 rounded">paginationTokens</code> lists. To change these controls and
          no other button, set the button&apos;s properties on the pagination&apos;s own class, as here.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={paginationProps} />
      </section>
    </div>
  )
}
