import { LevelBars } from '@refraction-ui/react-level-bars'
import { Glyph } from '../cast'

const levels = [
  0.2, 0.35, 0.3, 0.55, 0.4, 0.8, 0.95, 0.7, 1, 0.6, 0.85, 0.5, 0.9, 0.65, 0.4, 0.75, 0.55, 0.9, 0.7, 0.45, 0.6, 0.35, 0.5, 0.3,
  0.4, 0.2,
]

/** What the components page shows for Level Bars: a microphone being tried before a call. */
export default function Preview() {
  return (
    <div className="w-72 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4">
      <div className="flex items-center gap-3">
        <span className="flex size-9 items-center justify-center rounded-full bg-category-2-wash text-category-2-foreground">
          <Glyph name="mic" className="size-[1.125rem]" />
        </span>
        <span className="text-sm">
          <span className="block font-medium leading-5 text-foreground">Say something</span>
          <span className="block text-xs text-muted-foreground">Built-in microphone</span>
        </span>
      </div>
      <LevelBars className="mt-4" levels={levels} height={52} barWidth={5} gap={5} taper label="Microphone level" />
    </div>
  )
}
