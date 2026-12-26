import { tooltipContentVariants } from '@refraction-ui/react-tooltip'
import { Button } from '@refraction-ui/react-button'
import { Glyph, type GlyphName } from '../cast'

const actions: { label: string; icon: GlyphName }[] = [
  { label: 'Star', icon: 'star' },
  { label: 'Move', icon: 'folder' },
  { label: 'Remind me', icon: 'bell' },
  { label: 'Delete', icon: 'trash' },
]

/** What the components page shows for Tooltip: the tip drawn in place, open. */
export default function Preview() {
  return (
    <div className="flex flex-col items-center gap-2">
      <div className={tooltipContentVariants()}>Remind me on Monday</div>
      <div className="stage-lift flex gap-1 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-1.5">
        {actions.map(({ label, icon }) => (
          <Button key={label} variant={icon === 'bell' ? 'secondary' : 'ghost'} size="icon" aria-label={label}>
            <Glyph name={icon} className="size-5" />
          </Button>
        ))}
      </div>
    </div>
  )
}
