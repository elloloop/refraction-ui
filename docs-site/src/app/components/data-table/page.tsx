import { DataTableExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const dataTableProps = [
  { name: 'columns', type: 'DataTableColumn<T>[]', description: 'The columns, in their order. What each one takes is below.' },
  { name: 'data', type: 'T[]', description: 'The rows.' },
  { name: 'size', type: "'sm' | 'md' | 'lg'", default: "'md'", description: 'Text size and room in the cells: `sm` for many rows at once, `lg` for few.' },
  { name: 'sortBy', type: 'string', description: '`id` of the column it is sorted by. The table starts with it, sorts by itself when a header is pressed, and follows this when it changes.' },
  { name: 'sortDir', type: "'asc' | 'desc'", default: "'asc'", description: 'The direction of the sort. Followed like `sortBy`.' },
  { name: 'onSort', type: '(columnId: string, direction: SortDirection) => void', description: 'Called when a header is pressed. To control the sort, give both back as `sortBy` and `sortDir`.' },
  { name: 'filters', type: 'Record<string, string>', description: 'Text in the filters, by column `id`. Followed like `sortBy`.' },
  { name: 'onFilter', type: '(columnId: string, value: string) => void', description: 'Called when the text of a filter changes. To control the filters, give it back in `filters`.' },
  { name: 'filterLabel', type: '(column: DataTableColumn<T>) => string', description: 'Name of a filter for a screen reader. Left out it is "Filter" and the header.' },
  { name: 'filterPlaceholder', type: 'string', default: "'Filter...'", description: 'Text in a filter that is empty.' },
  { name: 'emptyMessage', type: 'ReactNode', default: "'No data available'", description: 'What is shown when there are no rows, or none that match.' },
  { name: 'loading', type: 'boolean', default: 'false', description: 'Rows are on their way. The header stays, and so do rows that are there, faded; without any, bars take their place.' },
  { name: 'loadingRows', type: 'number', default: '5', description: 'How many rows of bars there are.' },
  { name: 'loadingLabel', type: 'string', default: "'Loading…'", description: 'What a screen reader hears while rows load.' },
  { name: 'getRowKey', type: '(row: T, index: number) => string | number', description: 'A key that stays with its row. Left out it is the index, so give one when rows can be sorted.' },
  { name: 'getRowProps', type: '(row: T, index: number) => HTMLAttributes<HTMLTableRowElement>', description: 'Attributes and handlers for a row, such as `aria-selected`.' },
  { name: 'onRowClick', type: '(row: T, index: number) => void', description: 'Makes every row an action: it takes the focus, and a click, Enter or Space calls this.' },
  { name: 'selectable', type: 'boolean', default: 'false', description: 'Puts a box before each row to select it, and one in the header for all rows that are shown.' },
  { name: 'selectedIds', type: '(string | number)[]', description: 'The selected rows, each by its `getRowKey`, or by its place in `data` without one. Use it together with `onSelectedIdsChange`. Rows on other pages, or that a filter hides, stay in it.' },
  { name: 'defaultSelectedIds', type: '(string | number)[]', default: '[]', description: 'Rows that are selected at first, when the table keeps the selection itself.' },
  { name: 'onSelectedIdsChange', type: '(selectedIds: (string | number)[]) => void', description: 'Called with all selected rows when a box is ticked or unticked.' },
  { name: 'selectRowLabel', type: '(row: T, index: number) => string', description: 'Name of the box of a row. Left out it is "Select" and the first value of the row.' },
  { name: 'selectAllLabel', type: 'string', default: "'Select all rows'", description: 'Name of the box in the header. With pages it is "Select all rows on this page".' },
  { name: 'pageSize', type: 'number', description: 'How many rows a page has. The pages are then under the table, once there is more than one.' },
  { name: 'page', type: 'number', description: 'The page that is shown, from 1. Use it together with `onPageChange`.' },
  { name: 'defaultPage', type: 'number', default: '1', description: 'The page to start on, when the table keeps the page itself.' },
  { name: 'onPageChange', type: '(page: number) => void', description: 'Called with the page to show: when one is chosen, and with 1 when the rows are sorted or filtered.' },
  { name: 'caption', type: 'ReactNode', description: 'A line of text under the table that names it.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes for the `<table>`. Its other attributes, such as `aria-label`, pass through too.' },
  { name: 'wrapperClassName', type: 'string', description: 'Classes for the element around it, which scrolls when the table is too wide.' },
]

const columnProps = [
  { name: 'id', type: 'string', description: 'Its name in `sortBy`, `filters` and `onSort`.' },
  { name: 'header', type: 'ReactNode', description: 'What stands at the top.' },
  { name: 'accessor', type: '(row: T) => unknown', description: 'The value of a row, which sorting and filtering go by. Give an amount as a number and a day as a `Date`, and draw them with `cell`.' },
  { name: 'compare', type: '(a: T, b: T) => number', description: 'Orders two rows, ascending, in place of the order of their values.' },
  { name: 'cell', type: '(row: T, index: number) => ReactNode', description: 'Draws the cell. Left out, the value is shown as text.' },
  { name: 'sortable', type: 'boolean', default: 'false', description: 'Pressing the header sorts, and pressing it again turns the order around.' },
  { name: 'filterable', type: 'boolean', default: 'false', description: 'Puts a filter under the header.' },
  { name: 'numeric', type: 'boolean', default: 'false', description: 'Figures of one width that do not wrap, aligned to the end.' },
  { name: 'align', type: "'start' | 'center' | 'end'", default: "'start'", description: 'Alignment of the header and the cells. `numeric` makes it `end`.' },
  { name: 'className', type: 'string', description: 'Classes for the cells.' },
  { name: 'headerClassName', type: 'string', description: 'Classes for the header.' },
]

const usageCode = `import { DataTable } from '@refraction-ui/react'

const members = [
  { id: 1, name: 'Ada Lovelace', role: 'Engineer', files: 131 },
  { id: 2, name: 'Edsger Dijkstra', role: 'Designer', files: 9 },
]

export function Members() {
  return (
    <DataTable
      aria-label="Members"
      sortBy="name"
      getRowKey={(row) => row.id}
      columns={[
        { id: 'name', header: 'Name', accessor: (row) => row.name, sortable: true, filterable: true },
        { id: 'role', header: 'Role', accessor: (row) => row.role, sortable: true, filterable: true },
        { id: 'files', header: 'Files', accessor: (row) => row.files, sortable: true, numeric: true },
      ]}
      data={members}
    />
  )
}`

const astroCode = `---
import { DataTable } from '@refraction-ui/astro'

const members = [
  { name: 'Ada Lovelace', role: 'Engineer', files: 131 },
  { name: 'Edsger Dijkstra', role: 'Designer', files: 9 },
]
---

<DataTable
  aria-label="Members"
  sortBy="name"
  columns={[
    { id: 'name', header: 'Name', accessor: (row) => row.name, sortable: true, filterable: true },
    { id: 'role', header: 'Role', accessor: (row) => row.role, sortable: true, filterable: true },
    { id: 'files', header: 'Files', accessor: (row) => row.files, sortable: true, numeric: true },
  ]}
  data={members}
/>`

const richCode = `<DataTable
  aria-label="Orders"
  getRowKey={(order) => order.id}
  onRowClick={(order) => open(order.id)}
  columns={[
    { id: 'customer', header: 'Customer', accessor: (order) => order.customer, sortable: true,
      cell: (order) => <span className="font-medium">{order.customer}</span> },
    { id: 'items', header: 'Items', accessor: (order) => order.items, numeric: true, sortable: true },
    { id: 'total', header: 'Total', accessor: (order) => order.total, numeric: true, sortable: true,
      cell: (order) => order.total.toLocaleString('en-US', { style: 'currency', currency: 'USD' }) },
  ]}
  data={orders}
/>`

const sortCode = `const steps = ['Low', 'Normal', 'High']

const columns = [
  { id: 'due', header: 'Due', accessor: (task) => task.due, sortable: true,
    cell: (task) => task.due?.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }) ?? '–' },
  { id: 'priority', header: 'Priority', accessor: (task) => task.priority, sortable: true,
    compare: (a, b) => steps.indexOf(a.priority) - steps.indexOf(b.priority) },
]`

const controlledCode = `const [sort, setSort] = useState({ by: 'name', dir: 'asc' })
const [filters, setFilters] = useState({})

<DataTable
  sortBy={sort.by}
  sortDir={sort.dir}
  onSort={(by, dir) => setSort({ by, dir })}
  filters={filters}
  onFilter={(id, text) => setFilters({ ...filters, [id]: text })}
  columns={columns}
  data={members}
/>`

const selectCode = `const [selected, setSelected] = useState<string[]>([])

<DataTable
  aria-label="Invoices"
  selectable
  selectedIds={selected}
  onSelectedIdsChange={setSelected}
  pageSize={4}
  getRowKey={(invoice) => invoice.id}
  columns={columns}
  data={invoices}
/>`

const astroSelectCode = `<DataTable
  aria-label="Invoices"
  selectable
  selectedIds={['INV-204']}
  pageSize={4}
  getRowKey={(invoice) => invoice.id}
  columns={columns}
  data={invoices}
/>

<script>
  document.addEventListener('rfr-data-table-select', (event) => {
    console.log((event as CustomEvent).detail.selectedIds)
  })
</script>`

const sizeCode = `<DataTable size="sm" columns={columns} data={orders} />`

const loadingCode = `<DataTable columns={columns} data={orders ?? []} loading={!orders} loadingRows={3} />`

const brandCode = `/* Once for the whole app, or on any element around some data tables. */
:root {
  --rfr-data-table-head-fg: hsl(var(--foreground));
  --rfr-data-table-head-font-weight: 700;
  --rfr-data-table-padding-y: 1rem;
  --rfr-data-table-row-bg-hover: hsl(var(--accent));
  --rfr-data-table-filter-radius: 9999px;
}`

export default function DataTablePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Data Table</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Rows of data that sort by any column and filter as you type. You describe the columns, and the table does the
          rest.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">Press a header to sort, press it again to turn the order around, and type under a header to filter.</p>
        <DataTableExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own cells, and rows that act</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">cell</code> draws anything in a cell, <code className="text-xs bg-muted px-1 rounded-sm">numeric</code>{' '}
          lines figures up at the end, and <code className="text-xs bg-muted px-1 rounded-sm">onRowClick</code>{' '}
          makes each row an action for the mouse and the keyboard, in React only.
        </p>
        <DataTableExamples section="rich" />
        <CodeBlock code={richCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The order of a column</h2>
        <p className="text-sm text-muted-foreground">
          Numbers sort by amount, dates by time and text as in the reader&apos;s language. Rows without a value come
          last in both directions, and equal rows stay as the data has them. With{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">compare</code> a column has an order of its own.
        </p>
        <DataTableExamples section="order" />
        <CodeBlock code={sortCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sort and filter from outside</h2>
        <p className="text-sm text-muted-foreground">
          The table follows <code className="text-xs bg-muted px-1 rounded-sm">sortBy</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">sortDir</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">filters</code> when they change. Keep what it tells you and
          give it back, to have it in the address of the page or to clear all of it with one button. This is for React.
        </p>
        <CodeBlock code={controlledCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Select rows, page by page</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">selectable</code> puts a box before each row. The one in
          the header is for the rows that are shown, and a selection stays while the reader sorts, filters or goes to
          another page. <code className="text-xs bg-muted px-1 rounded-sm">pageSize</code> puts the pages under the
          table. In Astro <code className="text-xs bg-muted px-1 rounded-sm">selectedIds</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">page</code> are what it starts with, and it sends{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">rfr-data-table-select</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">rfr-page-change</code>.
        </p>
        <DataTableExamples section="select" />
        <CodeBlock frameworks={{ react: selectCode, astro: astroSelectCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">sm</code> shows many rows at once, and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">lg</code> gives a few of them room.
        </p>
        <DataTableExamples section="sizes" />
        <CodeBlock code={sizeCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">While rows load</h2>
        <p className="text-sm text-muted-foreground">
          The header does not move, and a row of bars is as high as a row of text. Rows that are there stay until the new
          ones come.
        </p>
        <DataTableExamples section="loading" />
        <CodeBlock code={loadingCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Rows, header, filters and type are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">dataTableTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">DataTable props</h2>
        <PropsTable props={dataTableProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">DataTableColumn</h2>
        <PropsTable props={columnProps} />
      </section>
    </div>
  )
}
