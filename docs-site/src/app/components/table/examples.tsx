'use client'

import * as React from 'react'
import {
  Table,
  TableHeader,
  TableBody,
  TableRow,
  TableHead,
  TableCell,
  TableCaption,
} from '@refraction-ui/react-table'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { StatusBadge } from '@refraction-ui/react-status-badge'
import { Button } from '@refraction-ui/react-button'

interface TableExamplesProps {
  section: 'basic' | 'compact' | 'selected'
}

const orders = [
  { id: '1001', customer: 'Ada Lovelace', status: 'Shipped', total: '$1,200.00' },
  { id: '1002', customer: 'Alan Turing', status: 'Pending', total: '$84.50' },
  { id: '1003', customer: 'Grace Hopper', status: 'Shipped', total: '$312.00' },
]

export function TableExamples({ section }: TableExamplesProps) {
  if (section === 'selected') return <SelectableOrders />
  const compact = section === 'compact'
  return (
    <div className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <Table density={compact ? 'compact' : 'default'} headTone={compact ? 'eyebrow' : 'default'}>
        <TableCaption className="border-t border-border-subtle pb-3">Orders placed this week</TableCaption>
        <TableHeader>
          <TableRow>
            <TableHead>Order</TableHead>
            <TableHead>Customer</TableHead>
            <TableHead>Status</TableHead>
            <TableHead align="end">Total</TableHead>
            {!compact && <TableHead align="end"><span className="sr-only">Actions</span></TableHead>}
          </TableRow>
        </TableHeader>
        <TableBody>
          {orders.map((o) => (
            <TableRow key={o.id}>
              <TableCell numeric className="text-muted-foreground">#{o.id}</TableCell>
              <TableCell className="font-medium">{o.customer}</TableCell>
              <TableCell>
                <StatusBadge label={o.status} dotColor={o.status === 'Shipped' ? 'success' : 'pending'} />
              </TableCell>
              <TableCell align="end" numeric>{o.total}</TableCell>
              {!compact && (
                <TableCell align="end">
                  <Button size="sm" variant="ghost" aria-label={`View order ${o.id}`}>
                    View
                  </Button>
                </TableCell>
              )}
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  )
}

function SelectableOrders() {
  const [chosen, setChosen] = React.useState(['1002'])
  return (
    <div className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead className="w-10"><span className="sr-only">Selected</span></TableHead>
            <TableHead>Customer</TableHead>
            <TableHead align="end">Total</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {orders.map((o) => (
            <TableRow key={o.id} selected={chosen.includes(o.id)}>
              <TableCell>
                <Checkbox
                  aria-label={`Select ${o.customer}`}
                  checked={chosen.includes(o.id)}
                  onCheckedChange={(on) =>
                    setChosen(on ? [...chosen, o.id] : chosen.filter((id) => id !== o.id))
                  }
                />
              </TableCell>
              <TableCell>{o.customer}</TableCell>
              <TableCell align="end" numeric>{o.total}</TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  )
}
