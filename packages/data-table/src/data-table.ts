import type { AccessibilityProps } from '@refraction-ui/shared'

export interface ColumnDef<T = Record<string, unknown>> {
  /** Unique column identifier */
  id: string
  /** Column header text */
  header: string
  /**
   * Value of this column for a row. Drives sorting, filtering and — when no
   * `cell` renderer is given — the rendered text. Optional for display-only
   * columns that set `cell`.
   */
  accessor?: (row: T) => unknown
  /**
   * Orders two rows of this column, ascending, in place of the order of their
   * values: for a status, a size or a version. The table turns it around for a
   * descending sort, and still puts rows without a value last.
   */
  compare?: (a: T, b: T) => number
  /**
   * Custom cell renderer. Framework adapters narrow the return type (React:
   * `ReactNode`). When omitted the cell renders `String(accessor(row))`.
   */
  cell?: (row: T, index: number) => unknown
  /** Horizontal alignment of header and cells. Defaults to `start`. */
  align?: DataTableAlign
  /** Numeric column: tabular figures, no wrapping, aligned to `end` unless `align` says otherwise. */
  numeric?: boolean
  /** Extra class for this column's data cells. */
  className?: string
  /** Extra class for this column's header cell. */
  headerClassName?: string
  /** Whether this column is sortable */
  sortable?: boolean
  /** Whether this column is filterable */
  filterable?: boolean
}

export type SortDirection = 'asc' | 'desc'

/** Horizontal alignment of a column (logical, RTL-safe). */
export type DataTableAlign = 'start' | 'center' | 'end'

/** A column's effective alignment: explicit `align`, else `end` for numeric columns. */
export function resolveColumnAlign(col: { align?: DataTableAlign; numeric?: boolean }): DataTableAlign {
  return col.align ?? (col.numeric ? 'end' : 'start')
}

/** The raw value of a column for a row (`undefined` without an accessor). */
export function getColumnValue<T>(col: { accessor?: (row: T) => unknown }, row: T): unknown {
  return col.accessor ? col.accessor(row) : undefined
}

function isEmptyValue(value: unknown): boolean {
  if (value instanceof Date) return Number.isNaN(value.getTime())
  return value == null || value === '' || Number.isNaN(value)
}

/**
 * How the values of a column compare. All of them decide it together: were a
 * date compared as text with one value and by time with another, the order
 * would not add up.
 */
function orderOfValues(values: unknown[]): (a: unknown, b: unknown) => number {
  const inOrder = (a: number | bigint, b: number | bigint) => (a < b ? -1 : a > b ? 1 : 0)
  if (values.every((value) => typeof value === 'number' || typeof value === 'bigint')) {
    return (a, b) => inOrder(a as number | bigint, b as number | bigint)
  }
  if (values.every((value) => value instanceof Date)) {
    return (a, b) => inOrder((a as Date).getTime(), (b as Date).getTime())
  }
  const collator = new Intl.Collator(undefined, { numeric: true })
  return (a, b) => collator.compare(String(a), String(b))
}

/**
 * Where each row stands when the column is sorted ascending. Rows that are
 * equal share a rank, and a row without a value has none. `null` when the
 * column has nothing to sort by.
 */
export function rankRows<T>(
  col: Pick<ColumnDef<T>, 'accessor' | 'compare'>,
  rows: T[],
): Array<number | null> | null {
  const { accessor, compare } = col
  if (!accessor && !compare) return null

  const entries = rows.map((row, index) => ({ row, index, value: getColumnValue(col, row) }))
  const filled = accessor ? entries.filter(({ value }) => !isEmptyValue(value)) : entries
  const order = orderOfValues(filled.map(({ value }) => value))
  const compareEntries = (a: (typeof entries)[number], b: (typeof entries)[number]) =>
    compare ? compare(a.row, b.row) : order(a.value, b.value)

  const ranks: Array<number | null> = rows.map(() => null)
  let rank = 0
  filled.sort(compareEntries).forEach((entry, i) => {
    if (i > 0 && compareEntries(filled[i - 1], entry) !== 0) rank += 1
    ranks[entry.index] = rank
  })
  return ranks
}

/** Orders two ranks of `rankRows`. No rank goes last, in both directions. */
export function compareRanks(a: number | null, b: number | null, direction: SortDirection): number {
  if (a === null || b === null) return Number(a === null) - Number(b === null)
  return direction === 'asc' ? a - b : b - a
}

/**
 * Stable React/DOM key for a row: `getRowKey` when given, else the row's
 * index. Prefer a `getRowKey` — index keys break row state on sort/filter.
 */
export function resolveRowKey<T>(
  row: T,
  index: number,
  getRowKey?: (row: T, index: number) => string | number,
): string | number {
  return getRowKey ? getRowKey(row, index) : index
}

/** What a row is known by: its `getRowKey`, or its place in the data. */
export type DataTableRowId = string | number

/** Where each of these rows stands in the data. The same row may be there twice. */
export function getRowPlaces<T>(data: readonly T[], rows: readonly T[]): number[] {
  const places = new Map<T, number[]>()
  data.forEach((row, place) => {
    const known = places.get(row)
    if (known) known.push(place)
    else places.set(row, [place])
  })
  return rows.map((row) => places.get(row)!.shift()!)
}

export interface DataTablePage {
  /** The page, from 1 */
  page: number
  totalPages: number
  /** Index of its first row */
  start: number
  /** Index after its last row */
  end: number
}

/**
 * The rows that one page shows. A page that is not there gives the one closest
 * to it. Without a `pageSize` one page has all rows.
 */
export function getTablePage(rowCount: number, page: number, pageSize = 0): DataTablePage {
  const size = Math.trunc(pageSize)
  if (!(size > 0 && size < rowCount)) return { page: 1, totalPages: 1, start: 0, end: rowCount }
  const totalPages = Math.ceil(rowCount / size)
  const shown = Math.min(Math.max(1, Math.trunc(page) || 1), totalPages)
  return { page: shown, totalPages, start: (shown - 1) * size, end: Math.min(shown * size, rowCount) }
}

/** State of the box that selects all of these rows, as Checkbox takes it. */
export function getSelectAllState(
  selectedIds: readonly DataTableRowId[],
  ids: readonly DataTableRowId[],
): boolean | 'indeterminate' {
  const selected = new Set(selectedIds)
  const count = ids.filter((id) => selected.has(id)).length
  if (count === 0) return false
  return count === ids.length ? true : 'indeterminate'
}

/** The selection once these rows are ticked or unticked. All other rows stay as they were. */
export function selectRows<Id extends DataTableRowId>(
  selectedIds: readonly Id[],
  ids: readonly Id[],
  selected: boolean,
): Id[] {
  if (selected) return [...new Set([...selectedIds, ...ids])]
  const unticked = new Set(ids)
  return selectedIds.filter((id) => !unticked.has(id))
}

/** What the box of a row is called: by the first value that the row has. */
export function getSelectRowLabel<T>(columns: Array<{ accessor?: (row: T) => unknown }>, row: T): string {
  const name = columns.map((col) => getColumnValue(col, row)).find((value) => !isEmptyValue(value))
  return name === undefined ? 'Select row' : `Select ${String(name)}`
}

export interface DataTableProps<T = Record<string, unknown>> {
  /** Column definitions */
  columns: ColumnDef<T>[]
  /** Data rows */
  data: T[]
  /** Current sort column */
  sortBy?: string
  /** Current sort direction */
  sortDir?: SortDirection
  /** Callback when sort changes */
  onSort?: (columnId: string, direction: SortDirection) => void
  /** Active filters: columnId -> filter value */
  filters?: Record<string, string>
}

export interface DataTableState<T = Record<string, unknown>> {
  sortedData: T[]
  sortBy: string | null
  sortDir: SortDirection
  filters: Record<string, string>
}

export interface DataTableAPI<T = Record<string, unknown>> {
  /** Current table state */
  state: DataTableState<T>
  /** Toggle sort for a column */
  sort(columnId: string): void
  /** Set a filter value for a column */
  setFilter(columnId: string, value: string): void
  /** Get ARIA and role props for a header cell */
  getHeaderProps(col: ColumnDef<T>): Partial<AccessibilityProps> & Record<string, unknown>
  /** Get props for a data cell */
  getCellProps(col: ColumnDef<T>, row: T): Record<string, unknown>
  /** Get props for a data row */
  getRowProps(row: T, index: number): Record<string, unknown>
}

export function createDataTable<T = Record<string, unknown>>(
  props: DataTableProps<T>,
): DataTableAPI<T> {
  const {
    columns,
    data,
    sortBy: initialSortBy,
    sortDir: initialSortDir = 'asc',
    onSort,
    filters: initialFilters,
  } = props

  let sortBy: string | null = initialSortBy ?? null
  let sortDir: SortDirection = initialSortDir
  let filters: Record<string, string> = { ...(initialFilters ?? {}) }

  function getFilteredData(): T[] {
    let result = [...data]

    for (const [columnId, filterValue] of Object.entries(filters)) {
      if (!filterValue) continue
      const col = columns.find((c) => c.id === columnId)
      if (!col?.accessor) continue
      const lowerFilter = filterValue.toLowerCase()
      result = result.filter((row) => {
        const cellValue = getColumnValue(col, row)
        return String(cellValue ?? '').toLowerCase().includes(lowerFilter)
      })
    }

    return result
  }

  function getSortedData(): T[] {
    const filtered = getFilteredData()

    if (!sortBy) return filtered

    const col = columns.find((c) => c.id === sortBy)
    const ranks = col && rankRows(col, filtered)
    if (!ranks) return filtered

    return filtered
      .map((row, index) => ({ row, rank: ranks[index] }))
      .sort((a, b) => compareRanks(a.rank, b.rank, sortDir))
      .map(({ row }) => row)
  }

  function sort(columnId: string): void {
    const col = columns.find((c) => c.id === columnId)
    if (!col?.sortable) return

    if (sortBy === columnId) {
      sortDir = sortDir === 'asc' ? 'desc' : 'asc'
    } else {
      sortBy = columnId
      sortDir = 'asc'
    }

    onSort?.(sortBy, sortDir)
  }

  function setFilter(columnId: string, value: string): void {
    filters = { ...filters, [columnId]: value }
  }

  function getHeaderProps(
    col: ColumnDef<T>,
  ): Partial<AccessibilityProps> & Record<string, unknown> {
    const props: Partial<AccessibilityProps> & Record<string, unknown> = {
      role: 'columnheader',
    }

    if (col.sortable) {
      if (sortBy === col.id) {
        props['aria-sort'] = sortDir === 'asc' ? 'ascending' : 'descending'
      } else {
        props['aria-sort'] = 'none'
      }
    }

    return props
  }

  function getCellProps(
    col: ColumnDef<T>,
    _row: T,
  ): Record<string, unknown> {
    return {
      role: 'cell',
      'data-column': col.id,
    }
  }

  function getRowProps(_row: T, index: number): Record<string, unknown> {
    return {
      role: 'row',
      'data-row-index': index,
    }
  }

  return {
    get state(): DataTableState<T> {
      return {
        get sortedData() {
          return getSortedData()
        },
        get sortBy() {
          return sortBy
        },
        get sortDir() {
          return sortDir
        },
        get filters() {
          return { ...filters }
        },
      }
    },
    sort,
    setFilter,
    getHeaderProps,
    getCellProps,
    getRowProps,
  }
}
