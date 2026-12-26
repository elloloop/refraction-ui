import { TableExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const tableProps = [
  {
    name: 'density',
    type: "'compact' | 'default'",
    default: "'default'",
    description: 'Room in every cell. Compact fits more rows on the screen.',
  },
  {
    name: 'headTone',
    type: "'default' | 'eyebrow'",
    default: "'default'",
    description: 'Look of the header. Eyebrow is small, spaced capitals.',
  },
  {
    name: 'fixed',
    type: 'boolean',
    default: 'false',
    description: 'Takes the column widths from the header row, whatever the cells hold.',
  },
  {
    name: 'containerClassName',
    type: 'string',
    description: 'CSS classes for the box around the table, in which a wide one scrolls sideways.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'CSS classes for the `<table>` itself.',
  },
]

const rowProps = [
  {
    name: 'selected',
    type: 'boolean',
    description:
      'Fills the row and tells a screen reader whether it is chosen. What chooses it, such as a checkbox, is in a cell. Leave it out where rows cannot be chosen.',
  },
]

const cellProps = [
  {
    name: 'align',
    type: "'start' | 'center' | 'end'",
    default: "'start'",
    description: 'Where the content stands in the cell. Give a header the same as its column.',
  },
  {
    name: 'numeric',
    type: 'boolean',
    default: 'false',
    description: '`TableCell` only. Figures of one width that never wrap, so that amounts line up.',
  },
  {
    name: 'scope',
    type: "'col' | 'row' | 'colgroup' | 'rowgroup'",
    default: "'col'",
    description: '`TableHead` only. Says to a screen reader what the header is for. Give `row` to one that starts a row.',
  },
]

const usageCode = `import {
  Table,
  TableBody,
  TableCaption,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@refraction-ui/react'

const orders = [
  { id: '1001', customer: 'Ada Lovelace', total: '$1,200.00' },
  { id: '1002', customer: 'Alan Turing', total: '$84.50' },
]

export function Orders() {
  return (
    <Table>
      <TableCaption>Orders placed this week</TableCaption>
      <TableHeader>
        <TableRow>
          <TableHead>Customer</TableHead>
          <TableHead align="end">Total</TableHead>
        </TableRow>
      </TableHeader>
      <TableBody>
        {orders.map((order) => (
          <TableRow key={order.id}>
            <TableCell>{order.customer}</TableCell>
            <TableCell align="end" numeric>{order.total}</TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  )
}`

const astroUsageCode = `---
import {
  Table,
  TableBody,
  TableCaption,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@refraction-ui/astro'

const orders = [
  { customer: 'Ada Lovelace', total: '$1,200.00' },
  { customer: 'Alan Turing', total: '$84.50' },
]
---

<Table>
  <TableCaption>Orders placed this week</TableCaption>
  <TableHeader>
    <TableRow>
      <TableHead>Customer</TableHead>
      <TableHead align="end">Total</TableHead>
    </TableRow>
  </TableHeader>
  <TableBody>
    {orders.map((order) => (
      <TableRow>
        <TableCell>{order.customer}</TableCell>
        <TableCell align="end" numeric>{order.total}</TableCell>
      </TableRow>
    ))}
  </TableBody>
</Table>`

const brandCode = `/* Once for the whole app, or on any element around some tables. */
:root {
  --rfr-table-head-bg: transparent;
  --rfr-table-head-font-weight: 700;
  --rfr-table-border: hsl(var(--foreground));
  --rfr-table-padding-y: 1rem;
  --rfr-table-font-size: 1rem;
}`

export default function TablePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Table</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Rows and columns, in parts that each stand for one HTML table element, so that a cell can
          hold any component. For sorting and filtering, use a Data Table.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Orders</h2>
        <p className="text-sm text-muted-foreground">
          A cell holds text, a badge or a button. Amounts stand at the end of their cell, in figures
          of one width.
        </p>
        <TableExamples section="basic" />
      </section>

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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Compact</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">density</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">headTone</code> on the table reach
          every cell. Here they are{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">compact</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">eyebrow</code>.
        </p>
        <TableExamples section="compact" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Selected rows</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">selected</code> on a row fills it and tells
          a screen reader. The boxes are cells of your own; a Data Table brings them itself.
        </p>
        <TableExamples section="selected" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Header, lines, room and type are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">tableTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Table props</h2>
        <PropsTable props={tableProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">TableRow props</h2>
        <PropsTable props={rowProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">TableHead and TableCell props</h2>
        <p className="text-sm text-muted-foreground">
          Every part takes the attributes of its HTML element as well, such as{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">colSpan</code>.
        </p>
        <PropsTable props={cellProps} />
      </section>
    </div>
  )
}
