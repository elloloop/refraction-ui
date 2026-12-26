'use client'

import { Badge, type BadgeVariant } from '@refraction-ui/react-badge'
import { DataTable } from '@refraction-ui/react-data-table'
import { cast, Face, type CastMember } from '../cast'

type Order = { who: CastMember; plan: string; state: string; variant: BadgeVariant; amount: number; day: string }

const orders: Order[] = [
  { who: 'katherine', plan: 'Enterprise', state: 'Paid', variant: 'success', amount: 4820, day: '12 Oct' },
  { who: 'grace', plan: 'Team', state: 'Paid', variant: 'success', amount: 2460, day: '11 Oct' },
  { who: 'ada', plan: 'Team', state: 'Pending', variant: 'warning', amount: 1980, day: '11 Oct' },
  { who: 'edsger', plan: 'Pro', state: 'Failed', variant: 'destructive', amount: 1240, day: '9 Oct' },
  { who: 'margaret', plan: 'Pro', state: 'Paid', variant: 'success', amount: 960, day: '8 Oct' },
  { who: 'alan', plan: 'Starter', state: 'Refunded', variant: 'secondary', amount: 320, day: '6 Oct' },
]

/** What the components page shows for DataTable: sorted by amount, with one row selected. */
export default function Preview() {
  return (
    <div className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <DataTable
        aria-label="Orders this month"
        // Where there is no room: four rows of two columns.
        className="[&_td]:py-2.5 [&_tr]:border-border @max-md:[&_tbody>tr:nth-child(n+5)]:hidden @max-md:[&_tr>*:nth-child(n+3)]:hidden"
        sortBy="amount"
        sortDir="desc"
        getRowKey={(order) => order.who}
        getRowProps={(order) =>
          order.who === 'ada' ? { 'aria-selected': true, className: 'bg-primary/10 [box-shadow:inset_2px_0_hsl(var(--primary))]' } : {}
        }
        columns={[
          {
            id: 'customer',
            header: 'Customer',
            accessor: (order) => cast[order.who],
            sortable: true,
            cell: (order) => (
              <span className="flex items-center gap-2.5 whitespace-nowrap font-medium">
                <Face who={order.who} size="sm" />
                {cast[order.who]}
              </span>
            ),
          },
          {
            id: 'state',
            header: 'Status',
            accessor: (order) => order.state,
            cell: (order) => <Badge variant={order.variant}>{order.state}</Badge>,
          },
          {
            id: 'plan',
            header: 'Plan',
            accessor: (order) => order.plan,
            cell: (order) => <span className="text-muted-foreground">{order.plan}</span>,
          },
          {
            id: 'amount',
            header: 'Amount',
            accessor: (order) => order.amount,
            sortable: true,
            numeric: true,
            cell: (order) => `$${order.amount.toLocaleString('en')}`,
          },
        ]}
        data={orders}
      />
    </div>
  )
}
