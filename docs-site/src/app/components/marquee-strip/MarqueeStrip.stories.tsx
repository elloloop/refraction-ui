import type * as React from 'react'
import { MarqueeStrip } from '@refraction-ui/react-marquee-strip'
import { MarqueeStripExamples } from './examples'

const meta = { title: 'Marketing/MarqueeStrip' }
export default meta

const tools = ['React', 'TypeScript', 'Tailwind CSS', 'Turborepo', 'pnpm', 'Vitest', 'Playwright', 'Storybook']

export const Static = { render: () => <MarqueeStripExamples section="static" /> }
export const Scrolling = {
  render: () => <MarqueeStripExamples section="scrolling" />,
}
export const ConceptTags = {
  render: () => <MarqueeStripExamples section="concept-tags" />,
}

/** With and without a label, more than one row, long and few items, moving, and narrow. */
export const Everything = {
  render: () => (
    <div className="grid gap-6">
      <MarqueeStrip label="Built with" items={tools.slice(0, 4)} />
      <MarqueeStrip items={tools.slice(0, 4)} />
      <MarqueeStrip
        label="Everything it can be used for"
        items={['Design systems', 'Marketing pages', 'Internal tools', 'Dashboards for people who look at many of them', ...tools]}
      />
      <MarqueeStrip scroll items={tools} />
      <MarqueeStrip scroll items={['Only', 'Two']} />
      <div className="w-60">
        <MarqueeStrip label="Built with" items={tools} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid gap-6"
      style={{
        '--rfr-marquee-strip-bg': 'hsl(var(--primary))',
        '--rfr-marquee-strip-border-width': '0px',
        '--rfr-marquee-strip-fg': 'hsl(var(--primary-foreground))',
        '--rfr-marquee-strip-label-fg': 'hsl(var(--primary-foreground))',
        '--rfr-marquee-strip-font-size': '1.125rem',
        '--rfr-marquee-strip-font-weight': '700',
        '--rfr-marquee-strip-gap': '2.5rem',
        '--rfr-marquee-strip-padding-y': '1.25rem',
        '--rfr-marquee-strip-fade': '5rem',
        '--rfr-marquee-strip-duration': '20s',
      } as React.CSSProperties}
    >
      <MarqueeStrip label="Built with" items={tools.slice(0, 5)} />
      <MarqueeStrip scroll items={tools} />
    </div>
  ),
}
