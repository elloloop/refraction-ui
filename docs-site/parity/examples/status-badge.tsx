import { StatusBadge } from '@refraction-ui/react-status-badge'
import type { Examples } from '../main'

const row = 'flex flex-wrap items-center gap-3'

const check = (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M5 12l5 5L20 7" />
  </svg>
)

const dots = ['primary', 'success', 'destructive', 'warning', 'info', 'pending', 'neutral', 'muted'] as const
const variants = ['primary', 'secondary', 'destructive', 'outline', 'success', 'warning', 'tertiary', 'positive', 'caution', 'done'] as const

const examples: Examples = {
  dots: () => (
    <div className={row}>
      {dots.map((color) => (
        <StatusBadge key={color} label={color} dotColor={color} />
      ))}
    </div>
  ),
  variants: () => (
    <div className={row}>
      {variants.map((variant) => (
        <StatusBadge key={variant} variant={variant} label={variant} />
      ))}
    </div>
  ),
  marks: () => (
    <div className={row}>
      <StatusBadge label="Allowed" icon={check} />
      <StatusBadge label="Passed" variant="success" icon={check} />
      <StatusBadge label="Stored" variant="secondary" icon={check} />
      <StatusBadge label="Off" />
    </div>
  ),
  pulsing: () => (
    <div className={row}>
      <StatusBadge label="Checking…" pulsing />
      <StatusBadge label="Deploying" variant="primary" pulsing />
      <StatusBadge label="Retrying" variant="secondary" pulsing dotColor="info" />
    </div>
  ),
  long: () => (
    <div className="flex w-60">
      <StatusBadge label="Waiting for Ada Lovelace to approve the change" dotColor="warning" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={row}>
      <StatusBadge label="Allowed" icon={check} />
      <StatusBadge label="Online" dotColor="success" />
    </div>
  ),
}
export default examples
