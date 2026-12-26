import { Card } from '@refraction-ui/react-card'
import { CardGrid } from '@refraction-ui/react-card-grid'
import type { CSSProperties } from 'react'
import { Glyph, type GlyphName } from '../cast'

const numbers: { label: string; value: string; icon: GlyphName; hue: string }[] = [
  { label: 'Visitors', value: '12,480', icon: 'people', hue: 'bg-category-1-wash text-category-1-foreground' },
  { label: 'Orders', value: '94', icon: 'gift', hue: 'bg-category-2-wash text-category-2-foreground' },
  { label: 'Reviews', value: '4.8', icon: 'star', hue: 'bg-category-3-wash text-category-3-foreground' },
  { label: 'Likes', value: '316', icon: 'heart', hue: 'bg-category-4-wash text-category-4-foreground' },
]

/** What the components page shows for CardGrid. */
export default function Preview() {
  return (
    <CardGrid
      columns={2}
      className="w-full"
      style={{ '--rfr-card-grid-gap': '0.625rem', '--rfr-card-grid-min-width': '7rem', '--rfr-card-padding-compact': '0.75rem' } as CSSProperties}
    >
      {numbers.map(({ label, value, icon, hue }) => (
        <Card key={label} padding="compact" className="stage-lift">
          <span className="flex items-center gap-2.5">
            <span className={`flex size-9 shrink-0 items-center justify-center rounded-full ${hue}`}>
              <Glyph name={icon} />
            </span>
            <span className="min-w-0">
              <span className="block text-lg font-semibold leading-6 tabular-nums">{value}</span>
              <span className="block text-xs leading-4 text-muted-foreground">{label}</span>
            </span>
          </span>
        </Card>
      ))}
    </CardGrid>
  )
}
