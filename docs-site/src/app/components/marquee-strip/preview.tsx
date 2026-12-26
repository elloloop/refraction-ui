import type * as React from 'react'
import { MarqueeStrip } from '@refraction-ui/react-marquee-strip'

const large = {
  '--rfr-marquee-strip-font-size': '1.375rem',
  '--rfr-marquee-strip-font-weight': '600',
  '--rfr-marquee-strip-gap': '3.2rem',
  '--rfr-marquee-strip-padding-y': '1rem',
  '--rfr-marquee-strip-bg': 'hsl(var(--card))',
} as React.CSSProperties

/** What the components page shows for MarqueeStrip: large names in a row, and a quiet strip of tags. */
export default function Preview() {
  return (
    <div className="w-full space-y-4">
      <MarqueeStrip className="stage-lift justify-center" style={large} items={['React', 'Astro', 'Flutter', 'Tailwind', 'Next.js']} />
      <MarqueeStrip
        className="hidden justify-center @md:flex"
        style={{ '--rfr-marquee-strip-bg': 'hsl(var(--card))' } as React.CSSProperties}
        label="Works with"
        items={['Vite', 'Storybook', 'Playwright', 'Vitest', 'TypeScript']}
      />
    </div>
  )
}
