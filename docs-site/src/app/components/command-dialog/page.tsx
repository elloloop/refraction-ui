import { CommandDialogExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'
const partHeading = 'pt-2 text-base font-semibold tracking-tight text-foreground'

const commandDialogProps = [
  { name: 'open', type: 'boolean', description: 'Whether it is open, when you keep that yourself. Goes with `onOpenChange`.' },
  { name: 'defaultOpen', type: 'boolean', default: 'false', description: 'Whether it is open at the start, when it keeps that itself.' },
  {
    name: 'onOpenChange',
    type: '(open: boolean) => void',
    description: 'Called when the shortcut, Esc, a click beside it or a choice opens or closes it.',
  },
  {
    name: 'shortcut',
    type: 'string | false',
    default: "'Mod+K'",
    description:
      'The keys that open and close it. `Mod` is ⌘ on Apple keyboards and Ctrl elsewhere; `Ctrl+K` and `Meta+K` mean exactly that. `false` for none.',
  },
  {
    name: 'platform',
    type: "'mac' | 'other'",
    description:
      'Which keyboard `Mod` stands for. Found out in the browser; give it to be sure, for example in a test.',
  },
  {
    name: 'groups',
    type: 'CommandDialogGroupData[]',
    description: 'What to list for the text typed so far.',
  },
  {
    name: 'groupOrder',
    type: 'string[]',
    description: 'Ids of the groups in the order to show them, whichever arrives first.',
  },
  {
    name: 'loading',
    type: 'boolean',
    default: 'false',
    description: 'Says that it is searching, at the end of the search field and to assistive tech.',
  },
  {
    name: 'onQueryChange',
    type: '(query: string) => void',
    description: "Called with the text at every change, and with `''` when the dialog closes.",
  },
  {
    name: 'filters',
    type: 'CommandDialogFilter[]',
    description: 'Filters under the search field, `{ id, label }` each. “All” is put in front. A result belongs to a filter by its `scope`.',
  },
  { name: 'activeFilter', type: 'string', description: 'Id of the chosen filter, when you keep it yourself.' },
  { name: 'defaultActiveFilter', type: 'string', default: "'all'", description: 'Id of the filter chosen at the start.' },
  { name: 'onActiveFilterChange', type: '(filterId: string) => void', description: 'Called with the id of the filter that was chosen.' },
  { name: 'allFilterLabel', type: 'string', default: "'All'", description: 'Name of the filter that shows everything.' },
  { name: 'filtersLabel', type: 'string', default: "'Filter results'", description: 'Accessible name of the row of filters.' },
  { name: 'recentItems', type: 'CommandDialogItemData[]', description: 'What was opened last, newest first, when you keep it yourself: to remember it after the page is closed. Shown until something is typed.' },
  { name: 'defaultRecentItems', type: 'CommandDialogItemData[]', description: 'What is under Recent at the start.' },
  {
    name: 'onRecentItemsChange',
    type: '(items: CommandDialogItemData[]) => void',
    description: 'Called after a choice with the new list: the chosen one first, each once, at most `maxRecentItems`.',
  },
  { name: 'maxRecentItems', type: 'number', default: '5', description: 'How many recent items are kept and shown.' },
  { name: 'recentHeading', type: 'string', default: "'Recent'", description: 'Heading above them.' },
  {
    name: 'onSelect',
    type: '(item: CommandDialogItemData) => void',
    description: 'Called with the chosen result. The dialog then closes.',
  },
  { name: 'title', type: 'string', default: "'Search'", description: 'Accessible name of the dialog and of its search field.' },
  { name: 'placeholder', type: 'string', default: "'Search or jump to…'", description: 'Shown while the search field is empty.' },
  { name: 'emptyLabel', type: 'string', default: "'No results found.'", description: 'Shown when there is nothing to list and nothing on its way.' },
  { name: 'loadingLabel', type: 'string', default: "'Searching…'", description: 'Shown and read out while `loading`.' },
  {
    name: 'formatResultCount',
    type: '(count: number) => string',
    default: "'1 result' / 'n results'",
    description: 'What is read out about the number of results.',
  },
  { name: 'className', type: 'string', description: 'Classes for the panel.' },
]

const groupProps = [
  { name: 'id', type: 'string', description: 'Required. Its name in `groupOrder`.' },
  { name: 'heading', type: 'string', description: 'Required. Shown above its results.' },
  { name: 'scope', type: 'string', description: 'The filter its results belong to, by the id of the filter.' },
  { name: 'items', type: 'CommandDialogItemData[]', description: 'Required. The results. A group without any is left out.' },
]

const itemProps = [
  { name: 'id', type: 'string', description: 'Required. One of its own: a second result with the same id is left out.' },
  { name: 'label', type: 'string', description: 'Required. The text, with the letters that match marked.' },
  { name: 'description', type: 'string', description: 'A second line in smaller text, marked in the same way.' },
  { name: 'scope', type: 'string', description: "Id of the filter it belongs to. Without one, the group's." },
  { name: 'icon', type: 'React.ReactNode', description: 'An icon or a face in front. It is hidden from assistive tech.' },
  { name: 'disabled', type: 'boolean', description: 'Shows it, but it cannot be chosen.' },
]

const usageCode = `import { useState } from 'react'
import { CommandDialog, type CommandDialogGroupData, type CommandDialogItemData } from '@refraction-ui/react'

const workspace: CommandDialogGroupData[] = [
  {
    id: 'people',
    heading: 'People',
    scope: 'people',
    items: [
      { id: 'ada', label: 'Ada Lovelace', description: 'Engineering' },
      { id: 'alan', label: 'Alan Turing', description: 'Research' },
    ],
  },
  {
    id: 'files',
    heading: 'Files',
    scope: 'files',
    items: [{ id: 'plan', label: 'Plan for next year.pdf', description: 'Shared by Katherine' }],
  },
]

const filters = [
  { id: 'people', label: 'People' },
  { id: 'files', label: 'Files' },
]

export function WorkspaceSearch({ onOpen }: { onOpen: (item: CommandDialogItemData) => void }) {
  const [query, setQuery] = useState('')
  const matches = (item: CommandDialogItemData) =>
    item.label.toLowerCase().includes(query.trim().toLowerCase())

  return (
    <CommandDialog
      title="Search workspace"
      placeholder="Search people and files…"
      filters={filters}
      groups={workspace.map((group) => ({ ...group, items: group.items.filter(matches) }))}
      onQueryChange={setQuery}
      onSelect={onOpen}
    />
  )
}`

const serverCode = `<CommandDialog
  title="Search the archive"
  groups={groups}
  groupOrder={['people', 'messages', 'files']}
  loading={isSearching}
  onQueryChange={search}
  onSelect={openItem}
/>`

const buttonCode = `<Button variant="outline" onClick={() => setOpen(true)}>
  Jump to a person
</Button>
<CommandDialog
  open={open}
  onOpenChange={setOpen}
  shortcut={false}
  title="Jump to a person"
  placeholder="Find a teammate…"
  groups={groups}
  onQueryChange={setQuery}
  onSelect={openPerson}
/>`

const brandCode = `:root {
  /* The dialog's place and size, and its filters. */
  --rfr-command-dialog-width: 42rem;
  --rfr-command-dialog-top: 20dvh;
  --rfr-command-dialog-chip-radius: 0;
  --rfr-command-dialog-chip-bg-selected: hsl(var(--foreground));
  --rfr-command-dialog-chip-fg-selected: hsl(var(--background));

  /* The panel is the dialog's, the search field the palette's, the rows every menu's. */
  --rfr-dialog-radius: 0;
  --rfr-command-field-height: 3.25rem;
  --rfr-menu-item-bg-active: hsl(var(--foreground));
  --rfr-menu-item-fg-active: hsl(var(--background));
}`

export default function CommandDialogPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Command Dialog</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Search that opens over any page with ⌘K, or Ctrl+K away from a Mac. It groups what was found, marks the letters
          that match, narrows by kind and remembers what was opened last.
        </p>
      </div>

      <section className="space-y-4">
        <CommandDialogExamples section="basic" />
        <p className="text-sm text-muted-foreground">
          What you open is under <em>Recent</em> the next time. Here the keys are ⌘J or Ctrl+J, because ⌘K opens the
          search of this site, which is a command dialog too.
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Render it once, near the root of the app. It opens, closes and marks the matches; the searching is yours: it
          tells you the text through <code className={code}>onQueryChange</code> and lists the{' '}
          <code className={code}>groups</code> you give back.
        </p>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Results from a server</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className={code}>loading</code> while the request is under way. The results already there stay until
          the new ones arrive, and <code className={code}>groupOrder</code> keeps the headings in place whichever source
          answers first.
        </p>
        <CommandDialogExamples section="async" />
        <CodeBlock frameworks={{ react: serverCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">From a button</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>shortcut={'{false}'}</code> only you open it. Use it for a second dialog, or give
          that one keys of its own, such as <code className={code}>shortcut=&quot;Mod+J&quot;</code>. Without{' '}
          <code className={code}>filters</code> there is no row of them.
        </p>
        <CommandDialogExamples section="no-shortcut" />
        <CodeBlock frameworks={{ react: buttonCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            A modal <code className={code}>role=&quot;dialog&quot;</code> named by its{' '}
            <code className={code}>title</code>. Focus goes to the search field when it opens, Tab stays inside, and
            focus goes back to where it was when it closes.
          </li>
          <li>
            Focus stays in the field while ↑ and ↓ move through the results, told through{' '}
            <code className={code}>aria-activedescendant</code>. Enter opens the highlighted one and Esc closes.
          </li>
          <li>
            The filters are a <code className={code}>role=&quot;radiogroup&quot;</code>, one Tab stop after the field:
            the arrow keys, Home and End move and choose. The chosen one is filled, bold and has a check mark, so it is
            not shown by colour alone.
          </li>
          <li>
            “Searching…” and the number of results are read out, because marked letters are not. Icons of the results are
            hidden from assistive tech.
          </li>
          <li>
            <code className={code}>Mod+K</code> binds ⌘K on Apple keyboards and Ctrl+K elsewhere, never both, so Ctrl+K
            still deletes to the end of the line in a text field on a Mac.
          </li>
          <li>
            The spinner and the transitions stop under <code className={code}>prefers-reduced-motion</code>.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, corners and sizes are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>commandDialogTokens</code> lists the dialog&apos;s own.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            A modal <code className={code}>role=&quot;dialog&quot;</code> named by a visually hidden
            title. Focus moves to the search input on open, Tab is trapped inside, and focus returns
            to whatever was focused before (the opener) when it closes.
          </li>
          <li>
            Results use Command&apos;s listbox pattern: focus stays in the input, ↑/↓ move the active
            option through <code className={code}>aria-activedescendant</code>, Enter selects,
            Escape closes.
          </li>
          <li>
            Filter chips are a <code className={code}>role=&quot;radiogroup&quot;</code> — exactly
            one scope is active, &quot;All&quot; included — with a single Tab stop after the input;
            arrow keys, Home and End move and select. The active chip is filled, bold and carries a
            check mark, so it is not shown by colour alone.
          </li>
          <li>
            A polite live region announces &quot;Searching…&quot; while loading and the result count
            once a query has run, because highlight marks are not reliably announced.
          </li>
          <li>
            Every filter has a visible <code className={code}>focus-visible</code> ring. In the
            search field the caret and the highlighted result show where you are. The spinner and
            transitions stop under <code className={code}>prefers-reduced-motion</code>.
            Item icons are decorative and hidden from assistive tech.
          </li>
          <li>
            <code className={code}>Mod+K</code> binds ⌘K on Apple platforms and Ctrl+K elsewhere —
            never both — and prevents the browser&apos;s own binding for that one combination. So
            Ctrl+K keeps deleting to the end of the line in macOS text fields. Pass{' '}
            <code className={code}>platform</code> to override detection, or an explicit{' '}
            <code className={code}>shortcut=&quot;Ctrl+K&quot;</code> to bind exactly that.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className={partHeading}>CommandDialog</h3>
        <PropsTable props={commandDialogProps} />
        <h3 className={partHeading}>CommandDialogGroupData</h3>
        <PropsTable props={groupProps} />
        <h3 className={partHeading}>CommandDialogItemData</h3>
        <PropsTable props={itemProps} />
      </section>
    </div>
  )
}
