import { SearchBarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const searchBarProps = [
  { name: 'value', type: 'string', description: 'The text of the field, when your page keeps it.' },
  { name: 'defaultValue', type: 'string', default: "''", description: 'The text it starts with, when the field keeps it. React only: in Astro, `value` is that text.' },
  { name: 'onValueChange', type: '(value: string) => void', description: 'Called on every change of the text. In Astro, listen for the `rfr-search-change` event.' },
  { name: 'onSearch', type: '(value: string) => void', description: 'Called with the text once nobody has typed for a moment, and at once on Enter. In Astro, listen for the `rfr-search` event.' },
  { name: 'debounceMs', type: 'number', default: '300', description: 'How long that moment is, in milliseconds.' },
  { name: 'loading', type: 'boolean', default: 'false', description: 'Shows the spinner, for as long as your search takes. It also shows between a letter and `onSearch`, and never by itself without `onSearch`. Astro cannot tell who listens: there it shows by itself in a bar with results or recent searches.' },
  { name: 'loadingLabel', type: 'string', default: "'Loading'", description: 'What a screen reader says of the spinner.' },
  { name: 'clearLabel', type: 'string', default: "'Clear search'", description: 'The name of the button that clears the field.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'The height and the text size, as those of an `Input`. The results have its text size.' },
  { name: 'recentSearches', type: 'string[]', default: '[]', description: 'What was searched for before, the newest first. They open below the bar while the focus is in it and it is empty. Choosing one puts it in the field and searches for it at once. Your page keeps the list.' },
  { name: 'recentLabel', type: 'string', default: "'Recent searches'", description: 'The words above them.' },
  { name: 'placeholder', type: 'string', default: "'Search...'", description: 'Shown while the field is empty. Other attributes of an `input` go to the field too: `aria-label`, `name`, `disabled`, `readOnly`.' },
  { name: 'children', type: 'ReactNode', description: '`SearchResults`, which opens right below the bar. It shows once there is some text and at least one row.' },
  { name: 'SearchResults', type: 'HTMLAttributes<HTMLUListElement>', description: 'The list. Give it an `aria-label`. With one, or with recent searches, the field is a `combobox` for a screen reader; without, a plain `searchbox`.' },
  { name: 'SearchResultItem', type: 'LiHTMLAttributes<HTMLLIElement>', description: 'One result. Its `onClick` is also called on Enter; `aria-disabled` lets the arrow keys pass it by.' },
]

const usageCode = `import { useState } from 'react'
import { SearchBar, SearchResults, SearchResultItem } from '@refraction-ui/react'

const guides = ['Take a payment', 'Payouts', 'Refund a payment', 'Invite a teammate']

export function GuideSearch() {
  const [query, setQuery] = useState('')
  const [results, setResults] = useState<string[]>([])

  const search = (value: string) =>
    setResults(guides.filter((guide) => guide.toLowerCase().includes(value.toLowerCase())))

  const choose = (guide: string) => {
    setQuery(guide)
    setResults([])
  }

  return (
    <SearchBar
      aria-label="Search guides"
      placeholder="Search guides"
      value={query}
      onValueChange={setQuery}
      onSearch={search}
    >
      <SearchResults aria-label="Guides">
        {results.map((guide) => (
          <SearchResultItem key={guide} onClick={() => choose(guide)}>
            {guide}
          </SearchResultItem>
        ))}
      </SearchResults>
    </SearchBar>
  )
}`

const recentCode = `const [recent, setRecent] = useState<string[]>([])

<SearchBar
  aria-label="Search guides"
  recentSearches={recent}
  onSearch={(value) => {
    search(value)
    setRecent((before) => [value, ...before.filter((one) => one !== value)].slice(0, 5))
  }}
/>`

const astroUsageCode = `---
import { SearchBar, SearchResults, SearchResultItem } from '@refraction-ui/astro'

const guides = ['Take a payment', 'Payouts', 'Refund a payment', 'Invite a teammate']
---

<SearchBar id="guides" aria-label="Search guides" placeholder="Search guides">
  <SearchResults aria-label="Guides" hidden>
    {guides.map((guide) => <SearchResultItem>{guide}</SearchResultItem>)}
  </SearchResults>
</SearchBar>

<script>
  const field = document.querySelector<HTMLInputElement>('#guides')
  const bar = field?.closest('[data-rfr-search-bar]')
  const list = bar?.querySelector<HTMLElement>('[role="listbox"]')
  const rows = [...(list?.querySelectorAll<HTMLElement>('[role="option"]') ?? [])]

  bar?.addEventListener('rfr-search', () => {
    const words = field!.value.toLowerCase()
    for (const row of rows) row.hidden = !row.textContent!.toLowerCase().includes(words)
    list!.hidden = !words || rows.every((row) => row.hidden)
  })
  bar?.addEventListener('rfr-search-change', () => {
    if (!field!.value) list!.hidden = true
  })
  for (const row of rows) {
    row.addEventListener('click', () => {
      field!.value = row.textContent!.trim()
      list!.hidden = true
    })
  }
</script>`

const brandCode = `/* Once for the whole app, or on any element around some search bars. */
:root {
  --rfr-search-bar-radius: 999px;
  --rfr-search-bar-height: 3rem;
  --rfr-search-bar-bg: hsl(var(--muted));
  --rfr-search-bar-border: transparent;

  /* The results are a menu, and follow what every menu reads. */
  --rfr-menu-radius: 1.25rem;
}`

export default function SearchBarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Search Bar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A search field that waits until you stop typing, a list of results below it, and a button that clears it.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Try “pay” or “team”. Up and down go through the results, Enter takes one, and Escape clears the field.
        </p>
        <SearchBarExamples section="basic" />
      </section>
      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Results</h2>
        <p className="text-sm text-muted-foreground">
          The rows are yours to fill: an icon, a name, and what kind of thing it is.
        </p>
        <SearchBarExamples section="open" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Recent searches</h2>
        <p className="text-sm text-muted-foreground">
          Press the empty field: what was searched for before opens below it. Search for something else, clear the
          field, and it is there too.
        </p>
        <SearchBarExamples section="recent" />
        <CodeBlock code={recentCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded">onSearch</code>, the spinner shows by itself while
          somebody types. Keep it there with <code className="text-xs bg-muted px-1 rounded">loading</code> until your
          results have come. A field that only filters, with{' '}
          <code className="text-xs bg-muted px-1 rounded">onValueChange</code>, shows none. A read-only one is filled:
          its text can be copied, and not changed.
        </p>
        <SearchBarExamples section="states" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, corner and size follows the theme until you set its custom property. The export{' '}
          <code className="text-xs bg-muted px-1 rounded">searchBarTokens</code> lists those of the field, and{' '}
          <code className="text-xs bg-muted px-1 rounded">menuTokens</code> those of every list.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={searchBarProps} />
      </section>
    </div>
  )
}
