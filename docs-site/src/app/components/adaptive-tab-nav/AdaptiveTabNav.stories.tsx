import * as React from 'react'
import { AdaptiveTabNav, type AdaptiveTabNavItem } from '@refraction-ui/react-adaptive-tab-nav'
import { AdaptiveTabNavExamples, ITEMS, type Section } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Navigation/AdaptiveTabNav' }
export default meta

export const InATopBar = { render: () => <AdaptiveTabNavExamples section="top-bar" /> }

const bar = 'flex items-center gap-4 rounded-[var(--radius)] border border-border bg-card px-4 py-2'

function Demo({
  items = ITEMS,
  start,
  label,
  style,
}: {
  items?: readonly AdaptiveTabNavItem<Section>[]
  start: Section | null
  label: string
  style?: React.CSSProperties
}) {
  const [active, setActive] = React.useState<Section | null>(start)
  return <AdaptiveTabNav items={items} active={active} onSelect={setActive} aria-label={label} style={style} />
}

const plain = ITEMS.map(({ id, label }) => ({ id, label }))
const long = ITEMS.map((item) => ({ ...item, label: `${item.label} and everything that goes with it` }))

/** With icons, without, on a page of no section, and in a bar with too little room. */
export const Everything = {
  render: () => (
    <div className="grid gap-4">
      <div className={bar}>
        <Demo label="Icons" start="home" />
      </div>
      <div className={bar}>
        <Demo label="Names only" items={plain} start="inbox" />
      </div>
      <div className={bar}>
        <Demo label="None is current" start={null} />
      </div>
      <div className={`${bar} max-w-md`}>
        <Demo label="Crowded" items={long} start="settings" />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div className={bar}>
      <Demo
        label="Sections"
        start="home"
        style={{
          '--rfr-tab-nav-target': '3.25rem',
          '--rfr-adaptive-tab-nav-radius': '0.5rem',
          '--rfr-adaptive-tab-nav-padding-x': '1.5rem',
          '--rfr-adaptive-tab-nav-gap': '0.5rem',
          '--rfr-nav-font-size': '1rem',
          '--rfr-nav-fg': 'hsl(var(--foreground))',
          '--rfr-nav-bg-current': 'hsl(var(--primary))',
          '--rfr-nav-fg-current': 'hsl(var(--primary-foreground))',
        } as React.CSSProperties}
      />
    </div>
  ),
}
