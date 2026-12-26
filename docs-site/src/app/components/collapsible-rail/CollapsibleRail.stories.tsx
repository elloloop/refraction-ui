import type * as React from 'react'
import { CollapsibleRailExamples, RailDemo } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Navigation/CollapsibleRail' }
export default meta

export const Default = { render: () => <CollapsibleRailExamples section="default" /> }
export const TertiarySurface = { render: () => <CollapsibleRailExamples section="tertiary" /> }

/** Both widths in both tones. On a narrow screen each one is an overlay, closed until it is asked for. */
export const Everything = {
  render: () => (
    <div className="grid gap-6">
      <RailDemo className="h-64" />
      <RailDemo className="h-64" defaultCollapsed />
      <RailDemo className="h-64" tone="tertiary" />
      <RailDemo className="h-64" tone="tertiary" defaultCollapsed />
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-collapsible-rail-toggle-size': '1.75rem',
        '--rfr-collapsible-rail-toggle-radius': '0.5rem',
        '--rfr-collapsible-rail-toggle-bg': 'hsl(var(--primary))',
        '--rfr-collapsible-rail-toggle-fg': 'hsl(var(--primary-foreground))',
        '--rfr-collapsible-rail-toggle-border': 'transparent',
        '--rfr-collapsible-rail-toggle-bg-hover': 'hsl(var(--foreground))',
        '--rfr-collapsible-rail-toggle-fg-hover': 'hsl(var(--background))',
        '--rfr-collapsible-rail-toggle-shadow': 'none',
        '--rfr-nav-radius': '9999px',
        '--rfr-nav-bg-current': 'hsl(var(--primary))',
        '--rfr-nav-fg-current': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <RailDemo className="h-64" />
    </div>
  ),
}
