import { describe, it, expect, vi } from 'vitest'
import {
  createDataTable,
  resolveColumnAlign,
  resolveRowKey,
  getRowPlaces,
  getTablePage,
  getSelectAllState,
  getSelectRowLabel,
  selectRows,
  getColumnValue,
  rankRows,
  compareRanks,
  tableVariants,
  headerVariants,
  cellVariants,
  rowVariants,
  dataTableTokens,
  type ColumnDef,
} from '../src/index.js'
import * as exported from '../src/index.js'

interface TestRow {
  name: string
  age: number
  city: string
}

const columns: ColumnDef<TestRow>[] = [
  { id: 'name', header: 'Name', accessor: (r) => r.name, sortable: true, filterable: true },
  { id: 'age', header: 'Age', accessor: (r) => r.age, sortable: true },
  { id: 'city', header: 'City', accessor: (r) => r.city, filterable: true },
]

const data: TestRow[] = [
  { name: 'Alice', age: 30, city: 'NYC' },
  { name: 'Bob', age: 25, city: 'LA' },
  { name: 'Charlie', age: 35, city: 'NYC' },
]

describe('createDataTable', () => {
  it('returns all data by default (no sort, no filter)', () => {
    const api = createDataTable({ columns, data })
    expect(api.state.sortedData).toHaveLength(3)
    expect(api.state.sortBy).toBeNull()
    expect(api.state.sortDir).toBe('asc')
  })

  it('returns empty filters by default', () => {
    const api = createDataTable({ columns, data })
    expect(api.state.filters).toEqual({})
  })
})

describe('sorting', () => {
  it('sorts ascending by name', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'asc' })
    const names = api.state.sortedData.map((r) => r.name)
    expect(names).toEqual(['Alice', 'Bob', 'Charlie'])
  })

  it('sorts descending by name', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'desc' })
    const names = api.state.sortedData.map((r) => r.name)
    expect(names).toEqual(['Charlie', 'Bob', 'Alice'])
  })

  it('sorts numerically by age', () => {
    const api = createDataTable({ columns, data, sortBy: 'age', sortDir: 'asc' })
    const ages = api.state.sortedData.map((r) => r.age)
    expect(ages).toEqual([25, 30, 35])
  })

  it('toggles sort direction when sorting same column', () => {
    const onSort = vi.fn()
    const api = createDataTable({ columns, data, onSort })
    api.sort('name')
    expect(onSort).toHaveBeenCalledWith('name', 'asc')
    api.sort('name')
    expect(onSort).toHaveBeenCalledWith('name', 'desc')
  })

  it('resets to asc when sorting a new column', () => {
    const onSort = vi.fn()
    const api = createDataTable({ columns, data, onSort })
    api.sort('name')
    api.sort('name') // now desc
    api.sort('age')  // should reset to asc
    expect(onSort).toHaveBeenLastCalledWith('age', 'asc')
  })

  it('ignores sort on non-sortable column', () => {
    const onSort = vi.fn()
    const api = createDataTable({ columns, data, onSort })
    api.sort('city') // city is not sortable
    expect(onSort).not.toHaveBeenCalled()
  })
})

describe('sorting by what the values are', () => {
  const order = (values: unknown[], sortDir: 'asc' | 'desc' = 'asc', col: Partial<ColumnDef<{ value: unknown }>> = {}) =>
    createDataTable({
      columns: [{ id: 'value', header: 'Value', accessor: (r) => r.value, sortable: true, ...col }],
      data: values.map((value) => ({ value })),
      sortBy: 'value',
      sortDir,
    }).state.sortedData.map((r) => r.value)

  it('sorts numbers by amount, with decimals and below zero', () => {
    const numbers = [10, 9, -1, 1.5, 1.25, -20, 0]
    expect(order(numbers)).toEqual([-20, -1, 0, 1.25, 1.5, 9, 10])
    expect(order(numbers, 'desc')).toEqual([10, 9, 1.5, 1.25, 0, -1, -20])
  })

  it('sorts numbers too large for a number among the others', () => {
    expect(order([10n ** 20n, 3, -5n])).toEqual([-5n, 3, 10n ** 20n])
  })

  it('sorts dates by time and not by the name of the weekday', () => {
    const friday = new Date(2026, 0, 2)
    const monday = new Date(2026, 1, 2)
    const earlier = new Date(2025, 11, 31)
    expect(order([monday, friday, earlier])).toEqual([earlier, friday, monday])
    expect(order([monday, friday, earlier], 'desc')).toEqual([monday, friday, earlier])
  })

  it('sorts text as the reader does: accents, capitals and numbers in it', () => {
    expect(order(['Zoe', 'éclair', 'Eve', 'item 10', 'item 9', 'apple'])).toEqual(['apple', 'éclair', 'Eve', 'item 9', 'item 10', 'Zoe'])
  })

  it('leaves text that looks like a version as it is', () => {
    expect(order(['1.10', '1.9', '1.2'])).toEqual(['1.2', '1.9', '1.10'])
  })

  it.each([
    [[3, null, 1, undefined, NaN, 2], [1, 2, 3], [3, 2, 1]],
    [['b', '', 'a', null], ['a', 'b'], ['b', 'a']],
    [[new Date(2), new Date(NaN), new Date(1)], [new Date(1), new Date(2)], [new Date(2), new Date(1)]],
  ])('puts empty values last in both directions: %j', (values, up, down) => {
    const rest = values.length - up.length
    expect(order(values).slice(0, up.length)).toEqual(up)
    expect(order(values, 'desc').slice(0, up.length)).toEqual(down)
    expect(order(values).slice(up.length)).toHaveLength(rest)
  })

  it('keeps rows that are equal as the data has them, in both directions', () => {
    const rows = [
      { id: 1, team: 'b' },
      { id: 2, team: 'a' },
      { id: 3, team: 'b' },
      { id: 4, team: 'a' },
    ]
    const ids = (sortDir: 'asc' | 'desc') =>
      createDataTable({ columns: [{ id: 'team', header: 'Team', accessor: (r) => r.team }], data: rows, sortBy: 'team', sortDir }).state.sortedData.map((r) => r.id)
    expect(ids('asc')).toEqual([2, 4, 1, 3])
    expect(ids('desc')).toEqual([1, 3, 2, 4])
  })

  it('does not touch the data it is given', () => {
    const rows = [{ value: 2 }, { value: 1 }]
    const api = createDataTable({ columns: [{ id: 'value', header: 'Value', accessor: (r) => r.value }], data: rows, sortBy: 'value' })
    expect(api.state.sortedData).toEqual([{ value: 1 }, { value: 2 }])
    expect(rows).toEqual([{ value: 2 }, { value: 1 }])
  })

  describe('compare', () => {
    const steps = ['draft', 'review', 'live']
    const compare = (a: { value: unknown }, b: { value: unknown }) => steps.indexOf(String(a.value)) - steps.indexOf(String(b.value))

    it('takes the place of the order of the values', () => {
      expect(order(['live', 'draft', 'review'], 'asc', { compare })).toEqual(['draft', 'review', 'live'])
      expect(order(['live', 'draft', 'review'], 'desc', { compare })).toEqual(['live', 'review', 'draft'])
    })

    it('is not asked about empty values, which stay last', () => {
      expect(order([null, 'live', 'draft'], 'asc', { compare })).toEqual(['draft', 'live', null])
      expect(order([null, 'live', 'draft'], 'desc', { compare })).toEqual(['live', 'draft', null])
    })

    it('sorts a column that has no accessor', () => {
      const api = createDataTable({
        columns: [{ id: 'size', header: 'Size', sortable: true, compare: (a, b) => a.w * a.h - b.w * b.h }],
        data: [{ w: 4, h: 4 }, { w: 1, h: 9 }],
        sortBy: 'size',
      })
      expect(api.state.sortedData).toEqual([{ w: 1, h: 9 }, { w: 4, h: 4 }])
    })
  })

  it('ranks rows for a page that cannot run the accessor', () => {
    const rows = [{ n: 5 }, { n: null }, { n: -1 }, { n: 5 }]
    expect(rankRows({ accessor: (r) => r.n }, rows)).toEqual([1, null, 0, 1])
    expect(rankRows({}, rows)).toBeNull()
    expect([1, null, 0].sort((a, b) => compareRanks(a, b, 'asc'))).toEqual([0, 1, null])
    expect([1, null, 0].sort((a, b) => compareRanks(a, b, 'desc'))).toEqual([1, 0, null])
  })
})

describe('filtering', () => {
  it('filters by column value', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('city', 'NYC')
    const cities = api.state.sortedData.map((r) => r.city)
    expect(cities).toEqual(['NYC', 'NYC'])
  })

  it('filters case-insensitively', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('name', 'alice')
    expect(api.state.sortedData).toHaveLength(1)
    expect(api.state.sortedData[0].name).toBe('Alice')
  })

  it('clears filter when empty string', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('city', 'NYC')
    expect(api.state.sortedData).toHaveLength(2)
    api.setFilter('city', '')
    expect(api.state.sortedData).toHaveLength(3)
  })

  it('supports initial filters', () => {
    const api = createDataTable({ columns, data, filters: { name: 'Bob' } })
    expect(api.state.sortedData).toHaveLength(1)
    expect(api.state.sortedData[0].name).toBe('Bob')
  })

  it('combines filter and sort', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'desc' })
    api.setFilter('city', 'NYC')
    const names = api.state.sortedData.map((r) => r.name)
    expect(names).toEqual(['Charlie', 'Alice'])
  })
})

describe('aria-sort', () => {
  it('returns aria-sort ascending for sorted column', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'asc' })
    const props = api.getHeaderProps(columns[0])
    expect(props['aria-sort']).toBe('ascending')
  })

  it('returns aria-sort descending for sorted column', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'desc' })
    const props = api.getHeaderProps(columns[0])
    expect(props['aria-sort']).toBe('descending')
  })

  it('returns aria-sort none for unsorted sortable column', () => {
    const api = createDataTable({ columns, data })
    const props = api.getHeaderProps(columns[0]) // name is sortable
    expect(props['aria-sort']).toBe('none')
  })

  it('does not return aria-sort for non-sortable column', () => {
    const api = createDataTable({ columns, data })
    const props = api.getHeaderProps(columns[2]) // city is not sortable
    expect(props['aria-sort']).toBeUndefined()
  })

  it('provides columnheader role', () => {
    const api = createDataTable({ columns, data })
    const props = api.getHeaderProps(columns[0])
    expect(props.role).toBe('columnheader')
  })
})

describe('getCellProps and getRowProps', () => {
  it('getCellProps returns cell role and data-column', () => {
    const api = createDataTable({ columns, data })
    const props = api.getCellProps(columns[0], data[0])
    expect(props.role).toBe('cell')
    expect(props['data-column']).toBe('name')
  })

  it('getRowProps returns row role and data-row-index', () => {
    const api = createDataTable({ columns, data })
    const props = api.getRowProps(data[0], 0)
    expect(props.role).toBe('row')
    expect(props['data-row-index']).toBe(0)
  })
})

describe('data table styles', () => {
  it('exports table variants', () => {
    const classes = tableVariants()
    expect(classes).toContain('w-full')
    expect(classes).toContain('text-[length:var(--rfr-data-table-font-size,var(--font-size-sm,0.875rem))]')
  })

  it('exports header variants with sortable', () => {
    const sortable = headerVariants({ sortable: 'true' })
    expect(sortable).toContain('cursor-pointer')
    const notSortable = headerVariants({ sortable: 'false' })
    expect(notSortable).not.toContain('cursor-pointer')
  })

  it('exports cell variants', () => {
    const classes = cellVariants()
    expect(classes).toContain('py-[var(--rfr-data-table-padding-y,0.5rem)]')
  })

  it('exports row variants', () => {
    const classes = rowVariants()
    expect(classes).toContain('border-b')
  })

  it('draws one line under the header: under the filters when there are some', () => {
    expect(headerVariants()).toContain('border-b')
    expect(headerVariants({ filtered: 'true' })).not.toContain('border-b')
    expect(exported.dataTableFilterCellClass).toContain('border-b')
  })

  it('keeps room for the arrow of a header that is not sorted', () => {
    expect(exported.dataTableSortIconClass.split(' ')).toContain('opacity-0')
    expect(exported.dataTableSortIconClass).not.toContain('hidden')
  })

  it('shows that a header sorts where there is no hover', () => {
    expect(exported.dataTableSortIconClass).toContain('[@media(hover:none)]:opacity-60')
  })

  it('draws a loading row on a line of text, so that it is as high as one with text', () => {
    const bar = exported.dataTableSkeletonClass.split(' ')
    expect(bar).toContain('inline-block')
    expect(bar).toContain('h-[0.75em]')
    expect(bar).toContain('motion-safe:animate-pulse')
  })

  it('centres a box and a loading bar in the height of their row', () => {
    const box = exported.dataTableSelectBoxClass.split(' ')
    expect(box).toContain('[display:flex]')
    expect(box).toContain('mx-auto')
    expect(box).not.toContain('align-middle')
    const bar = exported.dataTableSkeletonClass.split(' ')
    expect(bar).toContain('my-[calc((1lh-0.75em)/2)]')
    expect(bar).not.toContain('align-middle')
  })

  it('lines the header up with the cells of each size', () => {
    const header = headerVariants()
    expect(header).toContain('px-[var(--rfr-data-table-padding-x,0.75rem)]')
    expect(tableVariants({ size: 'sm' })).toContain('[--rfr-data-table-padding-x:var(--rfr-data-table-padding-x-sm,0.5rem)]')
    expect(tableVariants({ size: 'lg' })).toContain('[--rfr-data-table-padding-x:var(--rfr-data-table-padding-x-lg,1rem)]')
    expect(tableVariants()).not.toContain('[--rfr-data-table-padding-x:')
  })

  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      ...Object.values(exported).filter((value) => typeof value === 'string'),
      ...(['sm', 'md', 'lg'] as const).flatMap((size) => [tableVariants({ size }), cellVariants({ size })]),
      headerVariants({ sortable: 'true' }),
      rowVariants(),
      rowVariants({ selected: 'true' }),
    ].join(' ')
    for (const { variable, fallback } of Object.values(dataTableTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })
})

// ── Additional tests ──

describe('sorting - toggle ascending then descending', () => {
  it('first sort is ascending, second is descending', () => {
    const onSort = vi.fn()
    const api = createDataTable({ columns, data, onSort })
    api.sort('name')
    expect(onSort).toHaveBeenCalledWith('name', 'asc')
    expect(api.state.sortDir).toBe('asc')

    api.sort('name')
    expect(onSort).toHaveBeenCalledWith('name', 'desc')
    expect(api.state.sortDir).toBe('desc')
  })

  it('third sort on same column returns to ascending', () => {
    const onSort = vi.fn()
    const api = createDataTable({ columns, data, onSort })
    api.sort('name')  // asc
    api.sort('name')  // desc
    api.sort('name')  // asc
    expect(onSort).toHaveBeenLastCalledWith('name', 'asc')
  })

  it('sort direction reflects in sortedData order', () => {
    const api = createDataTable({ columns, data })
    api.sort('age')
    const asc = api.state.sortedData.map((r) => r.age)
    expect(asc).toEqual([25, 30, 35])

    api.sort('age')
    const desc = api.state.sortedData.map((r) => r.age)
    expect(desc).toEqual([35, 30, 25])
  })
})

describe('filtering - case insensitive', () => {
  it('filter value is case insensitive', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('name', 'ALICE')
    expect(api.state.sortedData).toHaveLength(1)
    expect(api.state.sortedData[0].name).toBe('Alice')
  })

  it('filter matches partial strings case insensitively', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('name', 'LI')
    // Matches "Alice" and "Charlie" (both contain "li")
    expect(api.state.sortedData).toHaveLength(2)
  })
})

describe('filtering - multiple column filters', () => {
  it('two filters combine with AND logic', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('city', 'NYC')
    api.setFilter('name', 'Alice')
    expect(api.state.sortedData).toHaveLength(1)
    expect(api.state.sortedData[0]).toEqual({ name: 'Alice', age: 30, city: 'NYC' })
  })

  it('contradictory filters produce empty results', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('city', 'NYC')
    api.setFilter('name', 'Bob') // Bob is in LA, not NYC
    expect(api.state.sortedData).toHaveLength(0)
  })

  it('clearing one filter while keeping another works', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('city', 'NYC')
    api.setFilter('name', 'Alice')
    expect(api.state.sortedData).toHaveLength(1)
    api.setFilter('name', '')
    expect(api.state.sortedData).toHaveLength(2) // both NYC rows
  })
})

describe('empty data', () => {
  it('handles empty data array', () => {
    const api = createDataTable({ columns, data: [] })
    expect(api.state.sortedData).toHaveLength(0)
  })

  it('sorting empty data does not throw', () => {
    const api = createDataTable({ columns, data: [] })
    api.sort('name')
    expect(api.state.sortedData).toHaveLength(0)
  })

  it('filtering empty data does not throw', () => {
    const api = createDataTable({ columns, data: [] })
    api.setFilter('name', 'test')
    expect(api.state.sortedData).toHaveLength(0)
  })
})

describe('aria-sort values', () => {
  it('aria-sort is ascending when sorted asc', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'asc' })
    expect(api.getHeaderProps(columns[0])['aria-sort']).toBe('ascending')
  })

  it('aria-sort is descending when sorted desc', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'desc' })
    expect(api.getHeaderProps(columns[0])['aria-sort']).toBe('descending')
  })

  it('aria-sort is none for unsorted but sortable column', () => {
    const api = createDataTable({ columns, data, sortBy: 'name', sortDir: 'asc' })
    // age column is sortable but not the current sort column
    expect(api.getHeaderProps(columns[1])['aria-sort']).toBe('none')
  })

  it('aria-sort is undefined for non-sortable column', () => {
    const api = createDataTable({ columns, data })
    // city column is filterable but not sortable
    expect(api.getHeaderProps(columns[2])['aria-sort']).toBeUndefined()
  })

  it('aria-sort updates after toggling sort', () => {
    const api = createDataTable({ columns, data })
    api.sort('name')
    expect(api.getHeaderProps(columns[0])['aria-sort']).toBe('ascending')
    api.sort('name')
    expect(api.getHeaderProps(columns[0])['aria-sort']).toBe('descending')
  })
})

describe('getRowProps - additional', () => {
  it('row index corresponds to position in data', () => {
    const api = createDataTable({ columns, data })
    expect(api.getRowProps(data[0], 0)['data-row-index']).toBe(0)
    expect(api.getRowProps(data[1], 1)['data-row-index']).toBe(1)
    expect(api.getRowProps(data[2], 2)['data-row-index']).toBe(2)
  })
})

describe('getCellProps - additional', () => {
  it('data-column matches column id for each column', () => {
    const api = createDataTable({ columns, data })
    expect(api.getCellProps(columns[0], data[0])['data-column']).toBe('name')
    expect(api.getCellProps(columns[1], data[0])['data-column']).toBe('age')
    expect(api.getCellProps(columns[2], data[0])['data-column']).toBe('city')
  })
})

describe('state - filters tracking', () => {
  it('state.filters reflects current filter state', () => {
    const api = createDataTable({ columns, data })
    api.setFilter('name', 'Bob')
    expect(api.state.filters).toEqual({ name: 'Bob' })
    api.setFilter('city', 'LA')
    expect(api.state.filters).toEqual({ name: 'Bob', city: 'LA' })
  })

  it('state.sortBy reflects current sort column', () => {
    const api = createDataTable({ columns, data })
    expect(api.state.sortBy).toBeNull()
    api.sort('name')
    expect(api.state.sortBy).toBe('name')
  })
})

describe('column helpers', () => {
  it('resolves alignment: explicit, numeric → end, else start', () => {
    expect(resolveColumnAlign({ align: 'center', numeric: true })).toBe('center')
    expect(resolveColumnAlign({ numeric: true })).toBe('end')
    expect(resolveColumnAlign({})).toBe('start')
  })

  it('resolves row keys from getRowKey or the index', () => {
    expect(resolveRowKey({ id: 'a' }, 3, (r) => r.id)).toBe('a')
    expect(resolveRowKey({ id: 'a' }, 3)).toBe(3)
  })

  it('skips sorting and filtering on display-only columns without an accessor', () => {
    const api = createDataTable({
      columns: [{ id: 'actions', header: 'Actions', sortable: true, filterable: true }],
      data: [{ n: 2 }, { n: 1 }],
      sortBy: 'actions',
      filters: { actions: 'x' },
    })
    expect(api.state.sortedData).toEqual([{ n: 2 }, { n: 1 }])
    expect(getColumnValue({}, { n: 1 })).toBeUndefined()
  })
})

describe('one page of the rows', () => {
  it('gives the rows of a page, and fewer on the last', () => {
    expect(getTablePage(7, 1, 3)).toEqual({ page: 1, totalPages: 3, start: 0, end: 3 })
    expect(getTablePage(7, 3, 3)).toEqual({ page: 3, totalPages: 3, start: 6, end: 7 })
  })

  it('gives the closest page for one that is not there', () => {
    expect(getTablePage(7, 9, 3).page).toBe(3)
    expect(getTablePage(7, 0, 3).page).toBe(1)
    expect(getTablePage(7, NaN, 3).page).toBe(1)
  })

  it('has one page without a size, with one that holds all rows, and without rows', () => {
    const all = { page: 1, totalPages: 1, start: 0, end: 7 }
    for (const size of [undefined, 0, -1, NaN, 7, Infinity]) expect(getTablePage(7, 2, size)).toEqual(all)
    expect(getTablePage(0, 2, 3)).toEqual({ page: 1, totalPages: 1, start: 0, end: 0 })
  })
})

describe('selected rows', () => {
  it('knows rows by their place in the data, also one that is there twice', () => {
    const [a, b] = [{ n: 1 }, { n: 1 }]
    expect(getRowPlaces([a, b, a], [b, a, a])).toEqual([1, 0, 2])
  })

  it('ticks the box for all rows, or draws a dash', () => {
    expect(getSelectAllState([], ['a', 'b'])).toBe(false)
    expect(getSelectAllState(['a', 'x'], ['a', 'b'])).toBe('indeterminate')
    expect(getSelectAllState(['b', 'x', 'a'], ['a', 'b'])).toBe(true)
    expect(getSelectAllState(['x'], [])).toBe(false)
  })

  it('leaves the rows it is not told of', () => {
    expect(selectRows(['x', 'a'], ['a', 'b'], true)).toEqual(['x', 'a', 'b'])
    expect(selectRows(['x', 'a', 'b'], ['a', 'b'], false)).toEqual(['x'])
  })

  it('names a row by its first value', () => {
    const named = [{}, { accessor: (row: { name?: string; n: number }) => row.name }, { accessor: (row: { n: number }) => row.n }]
    expect(getSelectRowLabel(named, { name: 'Ada', n: 0 })).toBe('Select Ada')
    expect(getSelectRowLabel(named, { name: '', n: 0 })).toBe('Select 0')
    expect(getSelectRowLabel([], { n: 0 })).toBe('Select row')
  })
})
