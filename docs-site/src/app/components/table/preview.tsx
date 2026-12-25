import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@refraction-ui/react-table'

const invoices = [
  { month: 'March', state: 'Open', dot: 'bg-category-3', amount: '$420.00' },
  { month: 'February', state: 'Paid', dot: 'bg-category-6', amount: '$384.50' },
  { month: 'January', state: 'Paid', dot: 'bg-category-6', amount: '$1,012.00' },
]

/** What the components page shows for Table. */
export default function Preview() {
  return (
    <div className="w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Invoice</TableHead>
            <TableHead>State</TableHead>
            <TableHead align="end">Amount</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {invoices.map(({ month, state, dot, amount }) => (
            <TableRow key={month}>
              <TableCell>{month}</TableCell>
              <TableCell>
                <span className="flex items-center gap-1.5">
                  <span className={`size-2 rounded-full ${dot}`} />
                  {state}
                </span>
              </TableCell>
              <TableCell align="end" numeric>{amount}</TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  )
}
