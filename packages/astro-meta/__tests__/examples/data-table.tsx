import { DataTable, type DataTableColumn } from '@refraction-ui/react-data-table'

/** The components page shows one with cells that are drawn, and sorted already. */
export const plain = (
  <DataTable
    columns={[
      { id: 'name', header: 'Name', accessor: ({ name }) => name, sortable: true, filterable: true },
      { id: 'plan', header: 'Plan', accessor: ({ plan }) => plan },
    ]}
    data={[
      { name: 'Grace Hopper', plan: 'Team' },
      { name: 'Ada Lovelace', plan: 'Pro' },
      { name: 'Alan Turing', plan: 'Free' },
    ]}
  />
)

const orders = [
  { id: 'A-10', total: 9.5, placed: new Date(2026, 1, 2), step: 'live' },
  { id: 'A-9', total: null, placed: new Date(2026, 0, 2), step: 'draft' },
  { id: 'A-8', total: -20, placed: new Date(2025, 11, 31), step: 'review' },
  { id: 'A-7', total: 10, placed: new Date(2026, 0, 5), step: 'draft' },
]
const steps = ['draft', 'review', 'live']
const orderColumns: DataTableColumn<(typeof orders)[number]>[] = [
  { id: 'id', header: 'Order', accessor: ({ id }) => id, sortable: true, filterable: true },
  { id: 'total', header: 'Total', accessor: ({ total }) => total, sortable: true, numeric: true },
  { id: 'placed', header: 'Placed', accessor: ({ placed }) => placed, sortable: true, cell: ({ placed }) => String(placed.getFullYear()) },
  { id: 'step', header: 'Step', accessor: ({ step }) => step, sortable: true, compare: (a, b) => steps.indexOf(a.step) - steps.indexOf(b.step) },
]

/** Amounts, dates and an order of its own, which the page's script sorts by without the code behind them. */
export const values = <DataTable columns={orderColumns} data={orders} sortBy="total" sortDir="desc" />

export const loading = <DataTable columns={orderColumns} data={[]} loading loadingRows={3} loadingLabel="Loading orders…" />

/** Rows that are there stay while others are fetched. */
export const refreshing = <DataTable columns={orderColumns} data={orders} loading />

/** Rows are known by their place in the data here, as an Astro page is not given a `getRowKey` by these examples. */
export const selected = (
  <DataTable columns={orderColumns} data={orders} sortBy="id" selectable defaultSelectedIds={[1]} selectRowLabel={({ id }) => `Select order ${id}`} />
)

export const pages = <DataTable columns={orderColumns} data={orders} selectable defaultSelectedIds={[0, 2, 3]} pageSize={2} defaultPage={2} />

/** One page is all there is, so it has no pages under it. */
export const onePage = <DataTable columns={orderColumns} data={orders} pageSize={10} selectable loading />

export const small = (
  <DataTable
    columns={orderColumns}
    data={orders}
    size="sm"
    selectable
    pageSize={3}
    caption="Orders of this year"
    filterLabel={({ id }) => `Search by ${id}`}
    filterPlaceholder="Search…"
  />
)

export const large = <DataTable columns={orderColumns} data={orders} size="lg" />

export const loadingSelectable = <DataTable columns={orderColumns} data={[]} loading loadingRows={2} selectable pageSize={5} />
