import { GifPickerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const gifPickerProps = [
  {
    name: 'results',
    type: 'GifPickerItem[]',
    description:
      'GIFs for the active tab and query: `{ id, previewUrl, animatedUrl, width, height, alt, title?, badge? }`. Duplicate ids and items with no safe image URL are dropped.',
  },
  {
    name: 'onSelect',
    type: '(item: GifPickerItem) => void',
    description: 'Called when the user picks a GIF.',
  },
  {
    name: 'onSearch',
    type: "(query: string, tab: 'popular' | 'recent' | 'yours') => void",
    description:
      'Called when it is time to load: with the query and the tab, once typing pauses, on Enter, and at once when the tab changes. The picker itself never fetches.',
  },
  {
    name: 'onLoadMore',
    type: '() => void',
    description: 'Called by the Load more button. Shown only together with `hasMore`.',
  },
  {
    name: 'hasMore',
    type: 'boolean',
    default: 'false',
    description: 'Whether there is another page to load.',
  },
  {
    name: 'status',
    type: "'ready' | 'loading' | 'error'",
    default: "'ready'",
    description:
      'State of your loader. With no results it shows skeletons or the error state; with results it keeps them and shows the status inline.',
  },
  {
    name: 'onRetry',
    type: '() => void',
    description: 'Shows a Try again button in the error state.',
  },
  {
    name: 'tab',
    type: "'popular' | 'recent' | 'yours'",
    description: 'The open tab, if you hold it yourself.',
  },
  {
    name: 'defaultTab',
    type: "'popular' | 'recent' | 'yours'",
    default: "'popular'",
    description: 'The tab that is open at first.',
  },
  {
    name: 'onTabChange',
    type: '(tab) => void',
    description: 'Called when the active tab changes.',
  },
  {
    name: 'tabs',
    type: "Array<'popular' | 'recent' | 'yours'>",
    default: "['popular', 'recent', 'yours']",
    description: 'Which tabs to show, in order. One alone is not shown as a tab.',
  },
  {
    name: 'defaultQuery',
    type: 'string',
    default: "''",
    description: 'Search text at first. The first `results` should be its answer.',
  },
  {
    name: 'debounceMs',
    type: 'number',
    default: '300',
    description: 'Milliseconds between the last key and `onSearch`.',
  },
  {
    name: 'columns',
    type: 'number',
    default: '3',
    description: 'Grid columns. Arrow-key navigation follows the same layout.',
  },
  {
    name: 'reducedMotion',
    type: 'boolean',
    description:
      'Shows still pictures to everyone. Left out, only readers who asked for less motion get them.',
  },
  {
    name: 'labels',
    type: 'GifPickerLabelOverrides',
    description:
      'Your words for any text, shown or read out: search, tabs, loading, errors, the empty grid, the number of results.',
  },
  {
    name: 'emptyState',
    type: 'React.ReactNode',
    description: 'Your own content for an empty grid, such as an upload button under Yours.',
  },
  {
    name: 'attribution',
    type: 'React.ReactNode',
    description: 'What your provider asks you to show, at the foot of the picker.',
  },
  {
    name: 'size',
    type: "'sm' | 'md' | 'lg'",
    default: "'md'",
    description: 'Maximum width of the panel.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the picker.',
  },
]

const usageCode = `import { useEffect, useState } from 'react'
import { GifPicker, type GifPickerItem, type GifPickerStatus, type GifPickerTab } from '@refraction-ui/react'
import { findGifs } from './gifs' // your provider, its answer mapped to GifPickerItem[]

export function MessageGifs({ onSend }: { onSend: (gif: GifPickerItem) => void }) {
  const [request, setRequest] = useState<{ query: string; tab: GifPickerTab }>({ query: '', tab: 'popular' })
  const [gifs, setGifs] = useState<GifPickerItem[]>([])
  const [status, setStatus] = useState<GifPickerStatus>('loading')

  useEffect(() => {
    let current = true
    setStatus('loading')
    findGifs(request.query, request.tab).then(
      (found) => {
        if (!current) return
        setGifs(found)
        setStatus('ready')
      },
      () => current && setStatus('error'),
    )
    return () => {
      current = false
    }
  }, [request])

  return (
    <GifPicker
      results={gifs}
      status={status}
      onSearch={(query, tab) => setRequest({ query, tab })}
      onRetry={() => setRequest({ ...request })}
      onSelect={onSend}
      attribution="Powered by your provider"
    />
  )
}`

const brandCode = `/* The surface is every menu's, the search field every field's: set once, and all of them change. */
:root {
  --rfr-menu-radius: 1.75rem;
  --rfr-input-radius: 999px;

  /* The picker's alone. */
  --rfr-gif-picker-padding: 1rem;
  --rfr-gif-picker-max-height: 26rem;
  --rfr-gif-picker-item-gap: 0.75rem;
  --rfr-gif-picker-item-radius: 1rem;
  --rfr-gif-picker-badge-bg: hsl(var(--foreground));
  --rfr-gif-picker-badge-fg: hsl(var(--background));
}`

export default function GifPickerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">GIF Picker</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Finds the right GIF for a message, among the popular ones, the last ones sent and your own. The GIFs come
          from any provider you like: you load them, and the picker does the rest.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Answer with a GIF</h2>
        <p className="text-sm text-muted-foreground">
          Search, switch tabs, load more and pick one. It is sent, and from then on it is under Recent. Under Yours, a
          badge says which GIFs are still in review.
        </p>
        <GifPickerExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Loading, error and empty</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded-sm">status</code> to what your loader is doing. With{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onRetry</code> the error offers another try. The words
          for an empty grid depend on the tab and the search.
        </p>
        <GifPickerExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Reduced motion</h2>
        <p className="text-sm text-muted-foreground">
          Readers who ask their system for less motion see the still{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">previewUrl</code> of each GIF.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">reducedMotion</code> shows it to everyone.
        </p>
        <GifPickerExamples section="reduced-motion" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every part is a custom property, and each one left out follows the theme.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">gifPickerTokens</code> lists its own, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">menuTokens</code> those every menu shares.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-1 pl-5 text-sm text-muted-foreground">
          <li>The picker is a labelled group with a labelled search box and a WAI-ARIA tab list (arrow keys, Home and End).</li>
          <li>
            The grid has one tab stop. Arrow keys move between GIFs, Home / End go to the ends of the
            row, and Ctrl + Home / End to the ends of the grid. Enter or Space picks the focused GIF.
          </li>
          <li>Each GIF is a button named by its alt text plus its badge, so “In review” is announced, not just shown.</li>
          <li>A polite live region announces the result count and the loading, error and empty states.</li>
          <li>Animated images switch to their still frame when the user prefers reduced motion.</li>
          <li>Every control shows a focus ring; GIF cells and action buttons are at least 44 px tall.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={gifPickerProps} />
      </section>
    </div>
  )
}
