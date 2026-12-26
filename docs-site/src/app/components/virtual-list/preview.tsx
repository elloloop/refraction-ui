import { VirtualList } from '@refraction-ui/react-virtual-list'
import { Face, cast, type CastMember } from '../cast'

const people = Object.keys(cast) as CastMember[]

const rows = Array.from({ length: 10_000 }, (_, i) => ({ id: i + 1, who: people[i % people.length] }))

/** What the components page shows for VirtualList: the top of a very long list, which fades where it goes on. */
export default function Preview() {
  return (
    <div className="relative w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <p className="flex items-baseline justify-between border-b border-border px-4 py-2.5 text-sm font-semibold text-foreground">
        Members
        <span className="text-xs font-normal tabular-nums text-muted-foreground">10,000</span>
      </p>
      <VirtualList
        items={rows}
        getItemKey={(row) => row.id}
        renderItem={(row) => (
          <div className="flex items-center gap-2.5 px-4 py-1.5 text-sm">
            <Face who={row.who} />
            <span className="truncate text-foreground">{cast[row.who]}</span>
            <span className="ms-auto text-xs tabular-nums text-muted-foreground">{row.id.toLocaleString('en')}</span>
          </div>
        )}
        estimatedItemSize={36}
        className="h-36 w-full overflow-hidden!"
        aria-label="10,000 people"
      />
      <div aria-hidden="true" className="pointer-events-none absolute inset-x-0 bottom-0 h-14 bg-gradient-to-t from-card to-transparent" />
    </div>
  )
}
