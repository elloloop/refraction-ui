import { StatusIndicator } from '@refraction-ui/react-status-indicator'
import type { Examples } from '../main'

const column = 'flex w-60 flex-col items-start gap-3'
const types = ['success', 'error', 'warning', 'info', 'pending', 'neutral'] as const

const examples: Examples = {
  types: () => (
    <div className={column}>
      {types.map((type) => (
        <StatusIndicator key={type} type={type} />
      ))}
    </div>
  ),
  labels: () => (
    <div className={column}>
      <StatusIndicator type="success" label="All systems running" />
      <StatusIndicator type="error">Build failed</StatusIndicator>
      <StatusIndicator type="info" label="Ada Lovelace is reviewing the change that was sent this morning" />
    </div>
  ),
  dots: () => (
    <div className="flex items-center gap-3">
      {types.map((type) => (
        <StatusIndicator key={type} type={type} showLabel={false} />
      ))}
    </div>
  ),
  pulse: () => (
    <div className={column}>
      <StatusIndicator type="success" pulse label="Live" />
      <StatusIndicator type="pending" pulse={false} label="Queued" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <StatusIndicator type="success" label="Online" />
    </div>
  ),
}
export default examples
