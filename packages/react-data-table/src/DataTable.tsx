import * as React from 'react'
import {
  createDataTable,
  tableVariants,
  headerVariants,
  cellVariants,
  rowVariants,
  resolveColumnAlign,
  getColumnValue,
  resolveRowKey,
  getRowPlaces,
  getSelectAllState,
  getSelectRowLabel,
  getTablePage,
  selectRows,
  dataTableAlignClass,
  dataTableNumericClass,
  dataTableSortButtonClass,
  dataTableSortButtonEndClass,
  dataTableSortIconClass,
  dataTableSortIconPath,
  dataTableActionRowClass,
  dataTableBusyBodyClass,
  dataTableCaptionClass,
  dataTableContainerClass,
  dataTableEmptyClass,
  dataTableFilterCellClass,
  dataTableFilterClass,
  dataTablePagerClass,
  dataTableSelectBoxClass,
  dataTableSelectCellClass,
  dataTableSelectHeadClass,
  dataTableSizeClass,
  dataTableSkeletonClass,
  dataTableSkeletonRowClass,
  dataTableStatusClass,
  type ColumnDef,
  type DataTableRowId,
  type DataTableSize,
  type SortDirection,
} from '@refraction-ui/data-table'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { Pagination } from '@refraction-ui/react-pagination'
import { cn, type DataAttributes } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Column definition (React): header and cell may be any ReactNode
// ---------------------------------------------------------------------------

export interface DataTableColumn<T = Record<string, unknown>>
  extends Omit<ColumnDef<T>, 'header' | 'cell'> {
  /** Header content. A string is also used for the filter input's label. */
  header: React.ReactNode
  /** Render the cell. Defaults to `String(accessor(row))`. */
  cell?: (row: T, index: number) => React.ReactNode
}

// ---------------------------------------------------------------------------
// DataTable
// ---------------------------------------------------------------------------

export interface DataTableProps<T = Record<string, unknown>, Id extends DataTableRowId = DataTableRowId>
  extends Omit<React.TableHTMLAttributes<HTMLTableElement>, 'children'> {
  columns: DataTableColumn<T>[]
  data: T[]
  /** Text size and room in the cells: `sm` for many rows at once, `lg` for few. */
  size?: DataTableSize
  /**
   * `id` of the column the rows are sorted by. The table starts with it, sorts
   * by itself when a header is pressed, and follows it whenever it changes.
   */
  sortBy?: string
  /** Direction of the sort. Followed like `sortBy`. */
  sortDir?: SortDirection
  /** Called when a header is pressed. To control the sort, give both back as `sortBy` and `sortDir`. */
  onSort?: (columnId: string, direction: SortDirection) => void
  /** Text in the filters, by column `id`. Followed like `sortBy`. */
  filters?: Record<string, string>
  /** Called when the text of a filter changes. To control the filters, give it back in `filters`. */
  onFilter?: (columnId: string, value: string) => void
  /** Name of a filter. Defaults to "Filter" and the header, or the `id` where the header is not a text. */
  filterLabel?: (column: DataTableColumn<T>) => string
  /** Text in a filter that is empty. */
  filterPlaceholder?: string
  emptyMessage?: React.ReactNode
  /**
   * Rows are on their way. The header and the filters stay. Rows that are
   * there already stay too, faded; without any, `loadingRows` rows of bars
   * take their place.
   */
  loading?: boolean
  /** How many rows of bars stand in while there is no row yet. */
  loadingRows?: number
  /** What a screen reader hears while rows load. */
  loadingLabel?: string
  /** Stable key per row. Defaults to the row index — pass one when rows can reorder. */
  getRowKey?: (row: T, index: number) => Id
  /** Extra attributes for a row (`data-*`, `aria-*`, className, handlers). */
  getRowProps?: (row: T, index: number) => React.HTMLAttributes<HTMLTableRowElement> & DataAttributes
  /**
   * Row action. Makes each row focusable (Tab) and activatable with click,
   * Enter or Space. Keep a real link/button in the row too when the action
   * needs an accessible name beyond the row's text.
   */
  onRowClick?: (row: T, index: number) => void
  /** Puts a box before each row to select it, and one in the header for all rows that are shown. */
  selectable?: boolean
  /**
   * The selected rows (controlled), each by its `getRowKey`, or by its place in
   * `data` without one. Rows on other pages, or that a filter hides, stay in it.
   */
  selectedIds?: readonly Id[]
  /** Rows that are selected at first, when the table keeps the selection itself. */
  defaultSelectedIds?: readonly Id[]
  /** Called with all selected rows when a box is ticked or unticked. */
  onSelectedIdsChange?: (selectedIds: Id[]) => void
  /** Name of the box of a row. Defaults to "Select" and the first value of the row. */
  selectRowLabel?: (row: T, index: number) => string
  /** Name of the box in the header. */
  selectAllLabel?: string
  /** How many rows a page has. The pages are then under the table, once there is more than one. */
  pageSize?: number
  /** The page that is shown, from 1 (controlled). Use it together with `onPageChange`. */
  page?: number
  /** The page to start on when the table keeps the page itself. */
  defaultPage?: number
  /** Called with the page to show: when one is chosen, and with 1 when the rows are sorted or filtered. */
  onPageChange?: (page: number) => void
  /** Table caption (rendered as `<caption>`). */
  caption?: React.ReactNode
  /** Class for the horizontal scroll wrapper. */
  wrapperClassName?: string
}

const ACTIVATION_KEYS = new Set(['Enter', ' '])

function sameFilters(a: Record<string, string> = {}, b: Record<string, string> = {}): boolean {
  return Object.keys({ ...a, ...b }).every((id) => (a[id] ?? '') === (b[id] ?? ''))
}

function defaultFilterLabel({ header, id }: { header: React.ReactNode; id: string }): string {
  return `Filter ${typeof header === 'string' || typeof header === 'number' ? header : id}`
}

export function DataTable<T = Record<string, unknown>, Id extends DataTableRowId = DataTableRowId>({
  columns,
  data,
  size = 'md',
  sortBy: givenSortBy,
  sortDir: givenSortDir = 'asc',
  onSort,
  filters: givenFilters,
  onFilter,
  filterLabel = defaultFilterLabel,
  filterPlaceholder = 'Filter...',
  className,
  emptyMessage = 'No data available',
  loading = false,
  loadingRows = 5,
  loadingLabel = 'Loading…',
  getRowKey,
  getRowProps,
  onRowClick,
  selectable = false,
  selectedIds: givenSelectedIds,
  defaultSelectedIds = [],
  onSelectedIdsChange,
  selectRowLabel,
  pageSize,
  selectAllLabel = pageSize === undefined ? 'Select all rows' : 'Select all rows on this page',
  page: givenPage,
  defaultPage = 1,
  onPageChange,
  caption,
  wrapperClassName,
  ...tableProps
}: DataTableProps<T, Id>) {
  const [sortBy, setSortBy] = React.useState<string | null>(givenSortBy ?? null)
  const [sortDir, setSortDir] = React.useState<SortDirection>(givenSortDir)
  const [filters, setFilters] = React.useState<Record<string, string>>(givenFilters ?? {})
  const [ownSelectedIds, setOwnSelectedIds] = React.useState<readonly Id[]>(defaultSelectedIds)
  const [ownPage, setOwnPage] = React.useState(defaultPage)

  // The props win when they change, and only then: a table that is given where
  // to start still sorts and filters by itself.
  const [given, setGiven] = React.useState({ sortBy: givenSortBy, sortDir: givenSortDir, filters: givenFilters })
  const newSortBy = given.sortBy !== givenSortBy
  const newSortDir = given.sortDir !== givenSortDir
  const newFilters = !sameFilters(given.filters, givenFilters)
  if (newSortBy || newSortDir || newFilters) {
    setGiven({ sortBy: givenSortBy, sortDir: givenSortDir, filters: givenFilters })
    if (newSortBy) setSortBy(givenSortBy ?? null)
    // A column that is sorted already keeps the direction the reader gave it.
    if (newSortDir || (newSortBy && givenSortBy !== sortBy)) setSortDir(givenSortDir)
    if (newFilters) setFilters(givenFilters ?? {})
    // Other rows come first now, unless the props only repeat what the table has told.
    if (
      (newSortBy && (givenSortBy ?? null) !== sortBy) ||
      (newSortDir && givenSortDir !== sortDir) ||
      (newFilters && !sameFilters(givenFilters, filters))
    ) setOwnPage(1)
  }

  const api = React.useMemo(
    () =>
      createDataTable<T>({
        // The core only reads id/accessor/compare/sortable/filterable; header
        // and cell are rendered here.
        columns: columns as unknown as ColumnDef<T>[],
        data,
        sortBy: sortBy ?? undefined,
        sortDir,
        onSort,
        filters,
      }),
    [columns, data, sortBy, sortDir, onSort, filters],
  )

  const goToPage = (next: number) => {
    setOwnPage(next)
    if (next !== (givenPage ?? ownPage)) onPageChange?.(next)
  }

  const handleSort = (columnId: string) => {
    const col = columns.find((c) => c.id === columnId)
    if (!col?.sortable) return
    const newDir: SortDirection = sortBy === columnId && sortDir === 'asc' ? 'desc' : 'asc'
    setSortBy(columnId)
    setSortDir(newDir)
    onSort?.(columnId, newDir)
    goToPage(1)
  }

  const handleFilter = (columnId: string, value: string) => {
    setFilters((prev) => ({ ...prev, [columnId]: value }))
    onFilter?.(columnId, value)
    goToPage(1)
  }

  const rows = api.state.sortedData
  const { page, totalPages, start, end } = getTablePage(rows.length, givenPage ?? ownPage, pageSize)
  const shownRows = rows.slice(start, end)
  const hasFilterable = columns.some((c) => c.filterable)

  const selectedIds = givenSelectedIds ?? ownSelectedIds
  const places = selectable && !getRowKey ? getRowPlaces(data, rows) : []
  const shownIds = selectable
    ? shownRows.map((row, i) => (getRowKey ? getRowKey(row, start + i) : (places[start + i] as Id)))
    : []
  const selected = new Set(selectedIds)
  const select = (ids: Id[], on: boolean) => {
    const next = selectRows(selectedIds, ids, on)
    if (givenSelectedIds === undefined) setOwnSelectedIds(next)
    onSelectedIdsChange?.(next)
  }

  const rowElementProps = (
    row: T,
    index: number,
  ): React.HTMLAttributes<HTMLTableRowElement> & DataAttributes => {
    const extra = getRowProps?.(row, index) ?? {}
    if (!onRowClick) return extra
    return {
      tabIndex: 0,
      ...extra,
      className: cn(dataTableActionRowClass, extra.className),
      onClick: (e) => {
        extra.onClick?.(e)
        // A press on the box, or beside it, only selects.
        const selects = e.target instanceof Element && e.target.closest('[data-select-cell]')
        if (!e.defaultPrevented && !selects) onRowClick(row, index)
      },
      onKeyDown: (e) => {
        extra.onKeyDown?.(e)
        // Only when the row itself is focused — not a control inside it.
        if (e.defaultPrevented || e.target !== e.currentTarget || !ACTIVATION_KEYS.has(e.key)) return
        e.preventDefault()
        onRowClick(row, index)
      },
    }
  }

  const table = (
    <div className={cn(dataTableContainerClass, wrapperClassName)}>
      {/* Always there: what is put into it later is read out, a new element may not be. */}
      <span aria-live="polite" className={dataTableStatusClass}>
        {loading ? loadingLabel : null}
      </span>
      <table className={cn(tableVariants({ size }), className)} role="table" aria-busy={loading || undefined} {...tableProps}>
        {caption != null && <caption className={dataTableCaptionClass}>{caption}</caption>}
        <thead>
          <tr role="row">
            {selectable && (
              <th
                role="columnheader"
                className={cn(headerVariants({ filtered: hasFilterable ? 'true' : 'false' }), dataTableSelectHeadClass)}
              >
                <Checkbox
                  className={dataTableSelectBoxClass}
                  aria-label={selectAllLabel}
                  checked={getSelectAllState(selectedIds, shownIds)}
                  disabled={shownIds.length === 0}
                  onCheckedChange={(checked) => select(shownIds, checked === true)}
                />
              </th>
            )}
            {columns.map((col) => {
              const headerProps = api.getHeaderProps(col as unknown as ColumnDef<T>)
              const align = resolveColumnAlign(col)
              return (
                <th
                  key={col.id}
                  {...headerProps}
                  className={cn(
                    headerVariants({
                      sortable: col.sortable ? 'true' : 'false',
                      filtered: hasFilterable ? 'true' : 'false',
                    }),
                    dataTableAlignClass[align],
                    col.headerClassName,
                  )}
                >
                  {col.sortable ? (
                    <button
                      type="button"
                      className={cn(dataTableSortButtonClass, align === 'end' && dataTableSortButtonEndClass)}
                      onClick={() => handleSort(col.id)}
                    >
                      {col.header}
                      <svg
                        className={dataTableSortIconClass}
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth={2}
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        aria-hidden="true"
                      >
                        <path d={dataTableSortIconPath} />
                      </svg>
                    </button>
                  ) : (
                    col.header
                  )}
                </th>
              )
            })}
          </tr>
          {hasFilterable && (
            <tr role="row" data-filter-row="true">
              {selectable && <th className={dataTableFilterCellClass} />}
              {columns.map((col) => (
                <th key={`filter-${col.id}`} className={dataTableFilterCellClass}>
                  {col.filterable ? (
                    <input
                      type="text"
                      // The field asks for no more than its least width, so what the
                      // column holds sizes it, not the width a browser gives an input.
                      size={1}
                      className={cn(dataTableFilterClass, dataTableAlignClass[resolveColumnAlign(col)])}
                      aria-label={filterLabel(col)}
                      value={filters[col.id] ?? ''}
                      onChange={(e) => handleFilter(col.id, e.target.value)}
                      placeholder={filterPlaceholder}
                    />
                  ) : null}
                </th>
              ))}
            </tr>
          )}
        </thead>
        <tbody className={loading && rows.length > 0 ? dataTableBusyBodyClass : undefined}>
          {loading && rows.length === 0 ? (
            Array.from({ length: loadingRows }, (_, index) => (
              <tr key={index} aria-hidden="true" className={cn(rowVariants(), dataTableSkeletonRowClass)}>
                {selectable && <td className={cn(cellVariants({ size }), dataTableSelectCellClass)} />}
                {columns.map((col) => (
                  <td key={col.id} className={cn(cellVariants({ size }), dataTableAlignClass[resolveColumnAlign(col)], col.className)}>
                    <span className={dataTableSkeletonClass} />
                  </td>
                ))}
              </tr>
            ))
          ) : rows.length === 0 ? (
            <tr role="row">
              <td colSpan={columns.length + (selectable ? 1 : 0)} className={dataTableEmptyClass} role="cell">
                {emptyMessage}
              </td>
            </tr>
          ) : (
            shownRows.map((row, i) => {
              const rowIndex = start + i
              const rowProps = rowElementProps(row, rowIndex)
              const isSelected = selectable && selected.has(shownIds[i])
              return (
              <tr
                key={resolveRowKey(row, rowIndex, getRowKey)}
                {...api.getRowProps(row, rowIndex)}
                aria-selected={selectable ? isSelected : undefined}
                {...rowProps}
                className={cn(rowVariants({ selected: isSelected ? 'true' : 'false' }), rowProps.className)}
              >
                {selectable && (
                  <td role="cell" data-select-cell="true" className={cn(cellVariants({ size }), dataTableSelectCellClass)}>
                    <Checkbox
                      className={dataTableSelectBoxClass}
                      aria-label={selectRowLabel?.(row, rowIndex) ?? getSelectRowLabel(columns, row)}
                      checked={isSelected}
                      onCheckedChange={(checked) => select([shownIds[i]], checked === true)}
                    />
                  </td>
                )}
                {columns.map((col) => (
                  <td
                    key={col.id}
                    {...api.getCellProps(col as unknown as ColumnDef<T>, row)}
                    className={cn(
                      cellVariants({ size }),
                      dataTableAlignClass[resolveColumnAlign(col)],
                      col.numeric && dataTableNumericClass,
                      col.className,
                    )}
                  >
                    {col.cell ? col.cell(row, rowIndex) : String(getColumnValue(col, row) ?? '')}
                  </td>
                ))}
              </tr>
              )
            })
          )}
        </tbody>
      </table>
    </div>
  )

  if (pageSize === undefined) return table
  return (
    <div>
      {table}
      {totalPages > 1 && (
        <div className={cn(dataTableSizeClass[size], dataTablePagerClass)}>
          <Pagination page={page} totalPages={totalPages} onPageChange={goToPage} />
        </div>
      )}
    </div>
  )
}
