'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { DataTable } from '@refraction-ui/react-data-table'
import { StatusBadge } from '@refraction-ui/react-status-badge'
import { cast, Face, type CastMember } from '../cast'

const card = 'overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card'

interface DataTableExamplesProps {
  section: 'basic' | 'rich' | 'order' | 'select' | 'sizes' | 'loading'
}

const orders = [
  { id: 'o-1001', customer: 'Ada Lovelace', items: 3, total: 1200 },
  { id: 'o-1002', customer: 'Alan Turing', items: 1, total: 84.5 },
  { id: 'o-1003', customer: 'Grace Hopper', items: 7, total: 312 },
]

function RichExample() {
  const [opened, setOpened] = React.useState<string | null>(null)
  return (
    <div className={card}>
      <DataTable
        aria-label="Orders"
        getRowKey={(row) => row.id}
        onRowClick={(row) => setOpened(row.customer)}
        columns={[
          { id: 'customer', header: 'Customer', accessor: (row) => row.customer, sortable: true,
            cell: (row) => <span className="font-medium">{row.customer}</span> },
          { id: 'items', header: 'Items', accessor: (row) => row.items, numeric: true, sortable: true },
          { id: 'total', header: 'Total', accessor: (row) => row.total, numeric: true, sortable: true,
            cell: (row) => row.total.toLocaleString('en-US', { style: 'currency', currency: 'USD' }) },
        ]}
        data={orders}
      />
      <p aria-live="polite" className="border-t border-border px-3 py-2.5 text-xs text-muted-foreground">
        {opened ? `Opened the order of ${opened}` : 'Click a row, or focus it and press Enter.'}
      </p>
    </div>
  )
}

const members: { who: CastMember; role: string; status: 'Active' | 'Away'; files: number }[] = [
  { who: 'grace', role: 'Engineer', status: 'Active', files: 48 },
  { who: 'ada', role: 'Engineer', status: 'Active', files: 131 },
  { who: 'katherine', role: 'Analyst', status: 'Away', files: 26 },
  { who: 'edsger', role: 'Designer', status: 'Active', files: 9 },
  { who: 'margaret', role: 'Product manager', status: 'Active', files: 73 },
]

const steps = ['Low', 'Normal', 'High']
const tasks: { name: string; due: Date | null; priority: string; hours: number }[] = [
  { name: 'Write the release notes', due: new Date(2026, 2, 9), priority: 'Normal', hours: 1.5 },
  { name: 'Choose a cover', due: null, priority: 'Low', hours: 0.25 },
  { name: 'Fix the sign-in page', due: new Date(2026, 1, 27), priority: 'High', hours: 10 },
  { name: 'Order the badges', due: new Date(2026, 2, 2), priority: 'Normal', hours: 2 },
]

const invoices = Array.from({ length: 10 }, (_, i) => ({
  id: `INV-${204 - i}`,
  customer: ['Ada Lovelace', 'Alan Turing', 'Grace Hopper'][i % 3]!,
  total: [1200, 84.5, 312, 960][i % 4]!,
}))

function SelectExample() {
  const [selected, setSelected] = React.useState<string[]>(['INV-203'])
  return (
    <div className="space-y-3">
      <div className="flex min-h-9 items-center gap-3 text-sm text-muted-foreground">
        <span aria-live="polite">{selected.length} selected</span>
        {selected.length > 0 && <Button variant="outline" size="sm" onClick={() => setSelected([])}>Clear</Button>}
      </div>
      <div className={card}>
        <DataTable
          aria-label="Invoices"
          selectable
          selectedIds={selected}
          onSelectedIdsChange={setSelected}
          pageSize={4}
          getRowKey={(row) => row.id}
          columns={[
            { id: 'id', header: 'Invoice', accessor: (row) => row.id, sortable: true },
            { id: 'customer', header: 'Customer', accessor: (row) => row.customer, sortable: true, filterable: true },
            { id: 'total', header: 'Total', accessor: (row) => row.total, sortable: true, numeric: true,
              cell: (row) => row.total.toLocaleString('en-US', { style: 'currency', currency: 'USD' }) },
          ]}
          data={invoices}
        />
      </div>
    </div>
  )
}

function LoadingExample() {
  const [state, setState] = React.useState<'first' | 'again' | 'here'>('first')
  React.useEffect(() => {
    if (state === 'here') return
    const timer = setTimeout(() => setState('here'), 2500)
    return () => clearTimeout(timer)
  }, [state])
  return (
    <div className="space-y-3">
      <div className="flex gap-2">
        <Button variant="outline" size="sm" onClick={() => setState('first')}>Start empty</Button>
        <Button variant="outline" size="sm" onClick={() => setState('again')}>Load again</Button>
      </div>
      <div className={card}>
        <DataTable
          aria-label="Latest orders"
          loading={state !== 'here'}
          loadingRows={orders.length}
          getRowKey={(row) => row.id}
          columns={[
            { id: 'id', header: 'Order', accessor: (row) => row.id, sortable: true },
            { id: 'customer', header: 'Customer', accessor: (row) => row.customer, sortable: true },
            { id: 'items', header: 'Items', accessor: (row) => row.items, numeric: true, sortable: true },
          ]}
          data={state === 'first' ? [] : orders}
        />
      </div>
    </div>
  )
}

export function DataTableExamples({ section }: DataTableExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={card}>
        <DataTable
          aria-label="Members"
          sortBy="name"
          getRowKey={(row) => row.who}
          emptyMessage="Nobody matches these filters."
          columns={[
            { id: 'name', header: 'Name', accessor: (row) => cast[row.who], sortable: true, filterable: true,
              cell: (row) => (
                <span className="flex items-center gap-2.5 whitespace-nowrap font-medium"><Face who={row.who} />{cast[row.who]}</span>
              ) },
            { id: 'role', header: 'Role', accessor: (row) => row.role, sortable: true, filterable: true },
            { id: 'status', header: 'Status', accessor: (row) => row.status, sortable: true,
              cell: (row) => <StatusBadge label={row.status} dotColor={row.status === 'Active' ? 'success' : 'muted'} /> },
            { id: 'files', header: 'Files', accessor: (row) => row.files, sortable: true, numeric: true },
          ]}
          data={members}
        />
      </div>
    )
  }

  if (section === 'rich') return <RichExample />

  if (section === 'order') {
    return (
      <div className={card}>
        <DataTable
          aria-label="Tasks"
          sortBy="due"
          getRowKey={(row) => row.name}
          columns={[
            { id: 'name', header: 'Task', accessor: (row) => row.name, sortable: true },
            { id: 'due', header: 'Due', accessor: (row) => row.due, sortable: true,
              cell: (row) => row.due?.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }) ?? '–' },
            { id: 'priority', header: 'Priority', accessor: (row) => row.priority, sortable: true,
              compare: (a, b) => steps.indexOf(a.priority) - steps.indexOf(b.priority) },
            { id: 'hours', header: 'Hours', accessor: (row) => row.hours, sortable: true, numeric: true },
          ]}
          data={tasks}
        />
      </div>
    )
  }

  if (section === 'select') return <SelectExample />

  if (section === 'sizes') {
    return (
      <div className="space-y-4">
        {(['sm', 'lg'] as const).map((size) => (
          <div key={size} className={card}>
            <DataTable
              aria-label={`Orders, ${size}`}
              size={size}
              getRowKey={(row) => row.id}
              columns={[
                { id: 'id', header: 'Order', accessor: (row) => row.id, sortable: true },
                { id: 'customer', header: 'Customer', accessor: (row) => row.customer, sortable: true },
                { id: 'items', header: 'Items', accessor: (row) => row.items, numeric: true, sortable: true },
              ]}
              data={orders}
            />
          </div>
        ))}
      </div>
    )
  }

  if (section === 'loading') return <LoadingExample />

  return null
}
