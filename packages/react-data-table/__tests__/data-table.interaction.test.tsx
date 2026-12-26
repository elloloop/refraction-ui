// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { DataTable, type DataTableColumn, type DataTableProps } from '../src/DataTable.js'
import type { SortDirection } from '@refraction-ui/data-table'

// React 19 expects this flag when running tests outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

interface Order {
  id: string
  total: number | null
  placed: Date
}

const orders: Order[] = [
  { id: 'b', total: 12.5, placed: new Date(2026, 1, 2) },
  { id: 'c', total: -3, placed: new Date(2026, 0, 2) },
  { id: 'a', total: null, placed: new Date(2025, 11, 31) },
  { id: 'd', total: 9, placed: new Date(2026, 0, 5) },
]

const columns: DataTableColumn<Order>[] = [
  { id: 'id', header: 'Order', accessor: (r) => r.id, sortable: true, filterable: true },
  { id: 'total', header: 'Total', accessor: (r) => r.total, sortable: true, numeric: true },
  { id: 'placed', header: 'Placed', accessor: (r) => r.placed, sortable: true, cell: (r) => r.placed.getFullYear() },
]

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

function render(props: Partial<DataTableProps<Order>> = {}) {
  act(() => root.render(<DataTable columns={columns} data={orders} {...props} />))
}

const ids = () => [...container.querySelectorAll('tbody tr td:first-child')].map((cell) => cell.textContent).join('')
const header = (name: string) =>
  [...container.querySelectorAll<HTMLElement>('th[role=columnheader]')].find((th) => th.textContent === name)!
const press = (name: string) => act(() => header(name).querySelector('button')!.click())
const filter = () => container.querySelector('input')!

function type(text: string) {
  act(() => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')!.set!.call(filter(), text)
    filter().dispatchEvent(new Event('input', { bubbles: true }))
  })
}

describe('DataTable that sorts and filters by itself', () => {
  it('sorts amounts and dates by what they are, with empty ones last', () => {
    render()
    press('Total')
    expect(ids()).toBe('cdba')
    press('Total')
    expect(ids()).toBe('bdca')
    press('Placed')
    expect(ids()).toBe('acdb')
  })

  it('starts with the props and goes on by itself, also when it is drawn again', () => {
    render({ sortBy: 'id', filters: {} })
    expect(ids()).toBe('abcd')
    press('Order')
    expect(ids()).toBe('dcba')
    type('b')
    render({ sortBy: 'id', filters: {} })
    expect(ids()).toBe('b')
    expect(filter().value).toBe('b')
    expect(header('Order').getAttribute('aria-sort')).toBe('descending')
  })

  it('sorts by the compare of a column', () => {
    const last = ['d', 'b']
    render({ columns: [{ ...columns[0], compare: (a, b) => last.indexOf(a.id) - last.indexOf(b.id) }] })
    press('Order')
    expect(ids()).toBe('cadb')
  })
})

describe('DataTable that is told how to sort and filter', () => {
  it('follows sortBy and sortDir', () => {
    render({ sortBy: 'id' })
    render({ sortBy: 'id', sortDir: 'desc' })
    expect(ids()).toBe('dcba')
    render({ sortBy: 'total', sortDir: 'desc' })
    expect(ids()).toBe('bdca')
    render()
    expect(ids()).toBe('bcad')
    expect(container.querySelector('[aria-sort=ascending], [aria-sort=descending]')).toBeNull()
  })

  it('takes the direction of the props for a new column, and keeps that of the reader for the same one', () => {
    render({ sortBy: 'id' })
    press('Total')
    press('Total')
    render({ sortBy: 'total' })
    expect(header('Total').getAttribute('aria-sort')).toBe('descending')
    render({ sortBy: 'id' })
    expect(header('Order').getAttribute('aria-sort')).toBe('ascending')
  })

  it('follows filters by what they say, not by which object says it', () => {
    render({ filters: { id: 'a' } })
    expect(ids()).toBe('a')
    render({ filters: { id: 'd' } })
    expect(ids()).toBe('d')
    expect(filter().value).toBe('d')
    type('c')
    render({ filters: { id: 'd' } })
    expect(ids()).toBe('c')
    render()
    expect(ids()).toBe('bcad')
    expect(filter().value).toBe('')
  })

  it('can be controlled in full', () => {
    const onSort = vi.fn()
    const onFilter = vi.fn()
    function Page() {
      const [sort, setSort] = React.useState<{ by: string; dir: SortDirection }>({ by: 'id', dir: 'desc' })
      const [filters, setFilters] = React.useState<Record<string, string>>({})
      return (
        <>
          <DataTable
            columns={columns}
            data={orders}
            sortBy={sort.by}
            sortDir={sort.dir}
            onSort={(by, dir) => {
              onSort(by, dir)
              setSort({ by, dir })
            }}
            filters={filters}
            onFilter={(id, value) => {
              onFilter(id, value)
              setFilters({ ...filters, [id]: value })
            }}
          />
          <button
            type="button"
            data-reset
            onClick={() => {
              setSort({ by: 'id', dir: 'desc' })
              setFilters({})
            }}
          >
            Reset
          </button>
        </>
      )
    }
    act(() => root.render(<Page />))
    expect(ids()).toBe('dcba')
    press('Total')
    expect(onSort).toHaveBeenLastCalledWith('total', 'asc')
    expect(ids()).toBe('cdba')
    type('d')
    expect(onFilter).toHaveBeenLastCalledWith('id', 'd')
    expect(ids()).toBe('d')
    act(() => container.querySelector<HTMLElement>('[data-reset]')!.click())
    expect(ids()).toBe('dcba')
    expect(filter().value).toBe('')
  })
})

describe('DataTable while rows load', () => {
  it('says so in a region that was there before', () => {
    render()
    const region = container.querySelector('[aria-live]')!
    expect(region.textContent).toBe('')
    render({ loading: true })
    expect(container.querySelector('[aria-live]')).toBe(region)
    expect(region.textContent).toBe('Loading…')
    expect(ids()).toBe('bcad')
  })

  it('shows bars where a filter leaves none of the rows that are there', () => {
    render({ loading: true })
    type('nobody')
    expect(container.querySelectorAll('tbody tr[aria-hidden=true]')).toHaveLength(5)
  })
})

describe('DataTable with rows to select', () => {
  const box = (name: string) => container.querySelector<HTMLElement>(`[role=checkbox][aria-label="${name}"]`)!
  const tick = (name: string) => act(() => box(name).click())
  const selectedRows = () =>
    [...container.querySelectorAll('tbody tr[aria-selected=true] td:nth-child(2)')].map((cell) => cell.textContent).join('')
  const byId = { selectable: true, getRowKey: (row: Order) => row.id }

  it('keeps the selection itself, with its rows as they are sorted', () => {
    const onSelectedIdsChange = vi.fn()
    render({ ...byId, defaultSelectedIds: ['c'], onSelectedIdsChange })
    expect(selectedRows()).toBe('c')
    tick('Select a')
    expect(onSelectedIdsChange).toHaveBeenLastCalledWith(['c', 'a'])
    press('Order')
    expect(selectedRows()).toBe('ac')
    expect(container.querySelector('tbody tr')!.className).toContain('--rfr-data-table-row-bg-selected')
    tick('Select a')
    expect(onSelectedIdsChange).toHaveBeenLastCalledWith(['c'])
  })

  it('selects the rows that are shown, and leaves those a filter hides', () => {
    const onSelectedIdsChange = vi.fn()
    render({ ...byId, defaultSelectedIds: ['b'], onSelectedIdsChange })
    expect(box('Select all rows').getAttribute('aria-checked')).toBe('mixed')
    type('d')
    expect(box('Select all rows').getAttribute('aria-checked')).toBe('false')
    tick('Select all rows')
    expect(onSelectedIdsChange).toHaveBeenLastCalledWith(['b', 'd'])
    tick('Select all rows')
    expect(onSelectedIdsChange).toHaveBeenLastCalledWith(['b'])
    type('nobody')
    expect((box('Select all rows') as HTMLButtonElement).disabled).toBe(true)
    expect(container.querySelector<HTMLTableCellElement>('tbody td')!.colSpan).toBe(4)
  })

  it('shows what it is given when it is controlled', () => {
    render({ ...byId, selectedIds: ['b'] })
    tick('Select a')
    expect(selectedRows()).toBe('b')
    render({ ...byId, selectedIds: ['a', 'b'] })
    expect(selectedRows()).toBe('ba')
  })

  it('knows rows by their place in the data without a key', () => {
    const onSelectedIdsChange = vi.fn()
    render({ selectable: true, sortBy: 'id', onSelectedIdsChange })
    tick('Select a')
    expect(onSelectedIdsChange).toHaveBeenLastCalledWith([2])
    expect(selectedRows()).toBe('a')
  })

  it('does not take a press on the box for one on the row', () => {
    const onRowClick = vi.fn()
    render({ ...byId, onRowClick, selectRowLabel: (row, index) => `${index}: ${row.id}` })
    tick('1: c')
    act(() => box('1: c').closest('td')!.click())
    expect(selectedRows()).toBe('c')
    expect(onRowClick).not.toHaveBeenCalled()
    act(() => container.querySelector<HTMLElement>('tbody td[data-column=id]')!.click())
    expect(onRowClick).toHaveBeenCalledOnce()
  })
})

describe('DataTable with pages', () => {
  const next = () => act(() => container.querySelector<HTMLElement>('[aria-label="Next page"]')!.click())
  const current = () => container.querySelector('[aria-current=page]')?.textContent

  it('shows a page, and the first one again when it is sorted or filtered', () => {
    const onPageChange = vi.fn()
    const onRowClick = vi.fn()
    render({ pageSize: 3, onPageChange, onRowClick })
    expect(ids()).toBe('bca')
    next()
    expect(ids()).toBe('d')
    act(() => container.querySelector<HTMLElement>('tbody tr')!.click())
    expect(onRowClick).toHaveBeenCalledWith(orders[3], 3)
    press('Order')
    expect(ids()).toBe('abc')
    expect(current()).toBe('1')
    expect(onPageChange.mock.calls).toEqual([[2], [1]])
    next()
    type('a')
    expect(ids()).toBe('a')
    expect(container.querySelector('[role=navigation]')).toBeNull()
  })

  it('goes back to the first page when it is sorted from outside', () => {
    render({ pageSize: 3, defaultPage: 2 })
    expect(ids()).toBe('d')
    render({ pageSize: 3, defaultPage: 2, sortBy: 'id' })
    expect(ids()).toBe('abc')
  })

  it('shows the page it is given when it is controlled', () => {
    const onPageChange = vi.fn()
    render({ pageSize: 2, page: 1, onPageChange })
    next()
    expect(onPageChange).toHaveBeenLastCalledWith(2)
    expect(ids()).toBe('bc')
    render({ pageSize: 2, page: 2, onPageChange })
    expect(ids()).toBe('ad')
  })

  it('shows the last page when the one it is on goes', () => {
    render({ pageSize: 1, defaultPage: 4 })
    render({ pageSize: 1, defaultPage: 4, data: orders.slice(0, 2) })
    expect(ids()).toBe('c')
    expect(current()).toBe('2')
  })

  it('selects the rows of its page', () => {
    const onSelectedIdsChange = vi.fn()
    render({ pageSize: 3, selectable: true, getRowKey: (row) => row.id, defaultSelectedIds: ['d'], onSelectedIdsChange })
    act(() => container.querySelector<HTMLElement>('[aria-label="Select all rows on this page"]')!.click())
    expect(onSelectedIdsChange).toHaveBeenLastCalledWith(['d', 'b', 'c', 'a'])
  })
})
