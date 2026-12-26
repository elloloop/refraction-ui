import type { FlowNode } from '@refraction-ui/react-flow-editor'
import { Glyph, type GlyphName } from '../cast'

const kinds: Record<string, { icon: GlyphName; line: string; hue: string }> = {
  order: { icon: 'inbox', line: 'From the shop', hue: 'bg-category-1-wash text-category-1-foreground' },
  stock: { icon: 'search', line: 'In stock?', hue: 'bg-category-3-wash text-category-3-foreground' },
  pay: { icon: 'bolt', line: 'Charge the card', hue: 'bg-category-6-wash text-category-6-foreground' },
  wait: { icon: 'bell', line: 'Give a new date', hue: 'bg-category-7-wash text-category-7-foreground' },
  ship: { icon: 'gift', line: 'Book a courier', hue: 'bg-category-5-wash text-category-5-foreground' },
  thanks: { icon: 'heart', line: 'Say thank you', hue: 'bg-category-4-wash text-category-4-foreground' },
}

/** What a step of an order looks like in its node: an icon, its name and what is done. */
export function OrderStep({ id, label }: FlowNode) {
  const { icon, line, hue } = kinds[id]
  return (
    <span className="flex size-full items-center gap-2.5 px-2.5 text-left">
      <span className={`flex size-8 shrink-0 items-center justify-center rounded-[calc(var(--radius)-2px)] ${hue}`}>
        <Glyph name={icon} />
      </span>
      <span className="min-w-0">
        <span className="block truncate text-[0.8125rem] font-medium leading-4 text-foreground">{label}</span>
        <span className="block truncate text-[0.6875rem] leading-4 text-muted-foreground">{line}</span>
      </span>
    </span>
  )
}
