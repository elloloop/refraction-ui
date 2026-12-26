import { CollapsibleRail, RailEdgeToggle } from '@refraction-ui/react-collapsible-rail'
import { Glyph, type GlyphName } from '../cast'

const icons: GlyphName[] = ['home', 'inbox', 'calendar']

const day = [
  { at: '09:00', what: 'Planning', hue: 'bg-category-1' },
  { at: '11:30', what: 'Call with Mina', hue: 'bg-category-2' },
  { at: '14:00', what: 'Site visit', hue: 'bg-category-3' },
]

/** What the components page shows for Collapsible rail: the rail folded to its icons, beside a page. */
export default function Preview() {
  return (
    <div className="flex h-44 w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background" aria-hidden="true">
      <CollapsibleRail collapsed open expandedWidth="13rem" collapsedWidth="3.5rem" className="border-e border-border bg-card">
        <RailEdgeToggle collapsed open />
        <div className="flex flex-col gap-0.5 p-2 pt-11">
          {icons.map((name) => (
            <span
              key={name}
              className={`flex size-10 items-center justify-center rounded-[calc(var(--radius)-2px)] ${name === 'calendar' ? 'bg-accent text-accent-foreground' : 'text-muted-foreground'}`}
            >
              <Glyph name={name} className="size-5" />
            </span>
          ))}
        </div>
      </CollapsibleRail>
      <div className="flex-1 p-4 ps-7">
        <p className="text-sm font-semibold text-foreground">Today</p>
        <ul className="mt-2.5 space-y-3">
          {day.map(({ at, what, hue }) => (
            <li key={at} className="flex items-stretch gap-2.5 text-xs">
              <span className={`w-1 rounded-full ${hue}`} />
              <span>
                <span className="block font-medium leading-4 text-foreground">{what}</span>
                <span className="block tabular-nums leading-4 text-muted-foreground">{at}</span>
              </span>
            </li>
          ))}
        </ul>
      </div>
    </div>
  )
}
