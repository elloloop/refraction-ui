import type * as React from 'react'
import {
  Table,
  TableHeader,
  TableBody,
  TableRow,
  TableHead,
  TableCell,
  TableCaption,
} from '@refraction-ui/react-table'
import { TableExamples } from './examples'

const meta = { title: 'Data Display/Table' }
export default meta

export const Basic = { render: () => <TableExamples section="basic" /> }
export const Compact = { render: () => <TableExamples section="compact" /> }
export const Selected = { render: () => <TableExamples section="selected" /> }

const card = 'overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card'

const plans = [
  { name: 'Starter', note: 'For trying things out', seats: '3', price: '$0.00' },
  { name: 'Team', note: 'Shared projects, roles and a history of every change that anybody has made to them', seats: '25', price: '$48.00' },
  { name: 'Company', note: 'Single sign-on', seats: '1,000', price: '$1,240.00' },
]

function Plans(props: React.ComponentProps<typeof Table>) {
  return (
    <Table {...props}>
      <TableHeader>
        <TableRow>
          <TableHead>Plan</TableHead>
          <TableHead>What it adds</TableHead>
          <TableHead align="center">Seats</TableHead>
          <TableHead align="end">Price</TableHead>
        </TableRow>
      </TableHeader>
      <TableBody>
        {plans.map((plan) => (
          <TableRow key={plan.name}>
            <TableCell>{plan.name}</TableCell>
            <TableCell className={props.fixed ? 'truncate' : undefined}>{plan.note}</TableCell>
            <TableCell align="center" numeric>{plan.seats}</TableCell>
            <TableCell align="end" numeric>{plan.price}</TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  )
}

/** Both densities and header looks; a fixed one, one too wide for its box, and an empty one. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-4 md:grid-cols-2">
      <div className={card}><Plans /></div>
      <div className={card}><Plans density="compact" headTone="eyebrow" /></div>
      <div className={card}><Plans headTone="eyebrow" fixed /></div>
      <div className={card}><Plans density="compact" className="min-w-[44rem]" /></div>
      <div className={card}>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Plan</TableHead>
              <TableHead align="end">Price</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            <TableRow>
              <TableCell colSpan={2} align="center" className="text-muted-foreground">No plans yet</TableCell>
            </TableRow>
          </TableBody>
        </Table>
      </div>
      <Table>
        <TableCaption>Without a card, with a caption</TableCaption>
        <TableBody>
          <TableRow><TableHead scope="row">Seats</TableHead><TableCell align="end" numeric>25</TableCell></TableRow>
          <TableRow><TableHead scope="row">Projects</TableHead><TableCell align="end" numeric>140</TableCell></TableRow>
        </TableBody>
      </Table>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-table-head-bg': 'transparent',
        '--rfr-table-head-fg': 'hsl(var(--foreground))',
        '--rfr-table-head-font-size': '0.875rem',
        '--rfr-table-head-font-weight': '700',
        '--rfr-table-head-height': '3rem',
        '--rfr-table-border': 'hsl(var(--foreground))',
        '--rfr-table-padding-x': '0',
        '--rfr-table-padding-y': '1rem',
        '--rfr-table-font-size': '1rem',
        '--rfr-table-caption-align': 'start',
      } as React.CSSProperties}
    >
      <Plans />
    </div>
  ),
}
