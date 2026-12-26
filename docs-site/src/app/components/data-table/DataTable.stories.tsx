import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { DataTable } from '@refraction-ui/react-data-table'
import { DataTableExamples } from './examples'

const sampleData = [
  { id: 1, name: 'Alice Johnson', role: 'Engineer', status: 'Active' },
  { id: 2, name: 'Bob Smith', role: 'Designer', status: 'Active' },
  { id: 3, name: 'Carol White', role: 'Product manager', status: 'Inactive' },
  { id: 4, name: 'Dave Brown', role: 'Engineer', status: 'Active' },
]

const meta: Meta<typeof DataTable> = {
  title: 'Data Display/DataTable',
  component: DataTable,
  argTypes: {},
  args: {
    data: sampleData,
    columns: [
      { id: 'name', header: 'Name', accessor: (row: any) => row.name, sortable: true, filterable: true },
      { id: 'role', header: 'Role', accessor: (row: any) => row.role, sortable: true },
      { id: 'status', header: 'Status', accessor: (row: any) => row.status, sortable: true },
    ]
  }
}

export default meta

type Story = StoryObj<typeof DataTable>

export const Default: Story = {
  render: (args) => (
    <DataTable {...args} />
  ),
}

export const RichCellsAndRowActions: Story = {
  render: () => <DataTableExamples section="rich" />,
}

const card = 'overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card'

const parts = [
  { id: 'a', name: 'Bearing, sealed', note: 'Fits the front and the rear axle of every model made since the last revision of the drawings', stock: 1240, price: 4.5 },
  { id: 'b', name: 'Chain', note: 'Cut to length', stock: 18, price: 32 },
  { id: 'c', name: 'Wheel', note: 'Built by hand', stock: 7, price: 189.9 },
]
type Part = (typeof parts)[number]

const partColumns = [
  { id: 'name', header: 'Part', accessor: (row: Part) => row.name, sortable: true, filterable: true },
  { id: 'stock', header: 'In stock', accessor: (row: Part) => row.stock, sortable: true, numeric: true, filterable: true },
  { id: 'price', header: 'Price', accessor: (row: Part) => row.price, sortable: true, numeric: true, cell: (row: Part) => `$${row.price.toFixed(2)}` },
]

export const OrderOfAColumn: Story = {
  render: () => <DataTableExamples section="order" />,
}

/** Boxes to select rows, with some of the page selected, and the pages under it. */
export const SelectAndPages: Story = {
  render: () => <DataTableExamples section="select" />,
}

/** Small and large, with boxes, filters, pages and a caption that line up with the cells. */
export const Sizes: Story = {
  render: () => (
    <div className="grid items-start gap-4">
      {(['sm', 'md', 'lg'] as const).map((size) => (
        <div key={size} className={card}>
          <DataTable size={size} columns={partColumns} data={parts} selectable pageSize={2} caption="Parts in stock" />
        </div>
      ))}
    </div>
  ),
}

/** Sorted both ways, filters empty and filled, rows that act, a selected row, no rows, rows that load, long text and a caption. */
export const Everything: Story = {
  render: () => (
    <div className="grid items-start gap-4 md:grid-cols-2">
      <div className={card}><DataTable columns={partColumns} data={parts} sortBy="name" /></div>
      <div className={card}>
        <DataTable columns={partColumns} data={parts} sortBy="price" sortDir="desc" filters={{ name: 'e' }} />
      </div>
      <div className={card}>
        <DataTable
          columns={[partColumns[0]!, { id: 'note', header: 'Notes', accessor: (row: Part) => row.note }, partColumns[2]!].map((col) => ({ ...col, filterable: false }))}
          data={parts}
          getRowKey={(row) => row.id}
          onRowClick={() => {}}
          getRowProps={(row) => (row.id === 'b' ? { 'aria-selected': true, className: 'bg-muted' } : {})}
        />
      </div>
      <div className={card}>
        <DataTable columns={partColumns} data={parts} filters={{ name: 'saddle' }} emptyMessage="No part is called that" />
      </div>
      <div className={card}>
        <DataTable columns={partColumns} data={parts} getRowKey={(row) => row.id} selectable defaultSelectedIds={['b']} onRowClick={() => {}} />
      </div>
      <div className={card}><DataTable columns={partColumns} data={[]} loading loadingRows={3} /></div>
      <div className={card}><DataTable columns={partColumns} data={parts} loading /></div>
      <DataTable
        caption="Without a card, with a caption"
        columns={[
          { id: 'name', header: 'Part', accessor: (row: Part) => row.name },
          { id: 'made', header: 'Made', accessor: () => 'Here', align: 'center' as const },
          { id: 'stock', header: 'In stock', accessor: (row: Part) => row.stock, numeric: true },
        ]}
        data={parts}
      />
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-data-table-head-fg': 'hsl(var(--foreground))',
        '--rfr-data-table-head-border': 'hsl(var(--foreground))',
        '--rfr-data-table-head-font-size': '0.875rem',
        '--rfr-data-table-head-font-weight': '700',
        '--rfr-data-table-padding-y': '1rem',
        '--rfr-data-table-filter-radius': '9999px',
        '--rfr-data-table-filter-bg': 'hsl(var(--muted))',
        '--rfr-data-table-filter-placeholder': 'hsl(var(--foreground)/0.75)',
        '--rfr-data-table-filter-border': 'transparent',
        '--rfr-data-table-filter-shadow': 'none',
        '--rfr-data-table-row-bg-hover': 'hsl(var(--accent))',
      } as React.CSSProperties}
    >
      <DataTable columns={partColumns} data={parts} sortBy="stock" sortDir="desc" />
    </div>
  ),
}
