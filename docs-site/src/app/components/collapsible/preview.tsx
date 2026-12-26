import { CollapsibleCard } from './examples'

/** What the components page shows for Collapsible: one section open, one closed. */
export default function Preview() {
  return (
    <div className="grid w-60 gap-2">
      <CollapsibleCard title="Shipping address" defaultOpen>
        221 Harbour Street
        <br />
        Flat 4, second floor
      </CollapsibleCard>
      <CollapsibleCard title="Instructions">Leave it with a neighbour.</CollapsibleCard>
    </div>
  )
}
