import { LinkCard } from '@refraction-ui/react-link-card'
import type { CSSProperties } from 'react'
import { Glyph, type GlyphName } from '../cast'

const links: { title: string; body: string; icon: GlyphName; hue: string }[] = [
  { title: 'Getting started', body: 'Install, sign in, first project', icon: 'bolt', hue: 'bg-category-1-wash text-category-1-foreground' },
  { title: 'Release notes', body: 'What changed this month', icon: 'gift', hue: 'bg-category-4-wash text-category-4-foreground' },
]

/** What the components page shows for LinkCard. */
export default function Preview() {
  return (
    <div className="flex w-full flex-col gap-3" style={{ '--rfr-link-card-padding': '0.875rem' } as CSSProperties}>
      {links.map(({ title, body, icon, hue }) => (
        <LinkCard key={title} href="#link-card" className="stage-lift flex items-center gap-3">
          <span className={`flex size-10 shrink-0 items-center justify-center rounded-[calc(var(--radius)-2px)] ${hue}`}>
            <Glyph name={icon} className="size-5" />
          </span>
          <span className="min-w-0 flex-1">
            <span className="block text-sm font-semibold leading-snug">{title}</span>
            <span className="mt-0.5 block truncate text-xs leading-normal text-muted-foreground">{body}</span>
          </span>
          <Glyph name="arrow" className="size-4 shrink-0 text-muted-foreground" />
        </LinkCard>
      ))}
    </div>
  )
}
