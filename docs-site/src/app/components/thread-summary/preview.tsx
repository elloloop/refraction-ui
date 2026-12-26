import { ThreadSummary } from '@refraction-ui/react-thread-summary'
import { Face, portraits } from '../cast'

/** What the components page shows for ThreadSummary: the line under the message it belongs to. */
export default function Preview() {
  return (
    <div className="flex w-full gap-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4">
      <Face who="barbara" size="sm" />
      <div className="min-w-0">
        <p className="text-sm font-semibold leading-5 text-foreground">Barbara</p>
        <p className="text-sm text-foreground">The draft is up. Tell me by Friday what is missing.</p>
        <ThreadSummary
          className="-ms-1.5 mt-2"
          participants={[
            { id: 'ada', name: 'Ada Lovelace', src: portraits.ada },
            { id: 'grace', name: 'Grace Hopper', src: portraits.grace },
            { id: 'alan', name: 'Alan Turing', src: portraits.alan },
          ]}
          label="12 replies"
          detail="2 h ago"
        />
      </div>
    </div>
  )
}
