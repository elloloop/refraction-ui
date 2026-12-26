import { Badge, type BadgeVariant } from '@refraction-ui/react-badge'

const INVOICES: { number: string; amount: string; state: string; variant: BadgeVariant }[] = [
  { number: 'INV-1042', amount: '$240', state: 'Paid', variant: 'success' },
  { number: 'INV-1043', amount: '$1,180', state: 'Due soon', variant: 'warning' },
  { number: 'INV-1044', amount: '$96', state: 'Overdue', variant: 'destructive' },
  { number: 'INV-1045', amount: '$410', state: 'Draft', variant: 'secondary' },
]

/** What the components page shows for Badge. */
export default function Preview() {
  return (
    <ul className="w-full max-w-[17.5rem] divide-y divide-border rounded-[var(--card-radius,var(--radius))] border border-border bg-card text-sm text-card-foreground">
      {INVOICES.map(({ number, amount, state, variant }) => (
        <li key={number} className="flex items-center gap-3 px-3.5 py-2.5 tabular-nums">
          <span className="font-medium">{number}</span>
          <span className="text-muted-foreground">{amount}</span>
          <Badge variant={variant} className="ms-auto">{state}</Badge>
        </li>
      ))}
    </ul>
  )
}
