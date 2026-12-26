import * as React from 'react'
import { Input } from '@refraction-ui/react-input'
import { VersionSelector, latestBadgeVariants } from '@refraction-ui/react-version-selector'
import { VersionSelectorExamples } from './examples'
import { OpenList } from './open-list'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/VersionSelector' }
export default meta

export const Basic = {
  render: () => <VersionSelectorExamples section="basic" />,
}

const versions = [
  { value: '4.2', label: 'v4.2', isLatest: true },
  { value: '4.1', label: 'v4.1' },
  { value: '4.0', label: 'v4.0' },
  { value: '3.9', label: 'v3.9' },
]
const longName = 'v4.2.0-nightly.20260412.5f3a9c1e77.linux-arm64-with-debug-symbols'
const long = [{ value: 'long', label: longName, isLatest: true }, ...versions.slice(1)]

/** A real one that opens itself: its list opens at the choice. */
function OpensItself() {
  const ref = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => ref.current?.querySelector('button')?.click(), [])
  return <VersionSelector ref={ref} value="4.1" versions={versions} className="w-60" />
}

/** Beside an Input, empty, chosen, the latest, long, and the list open. */
export const Everything = {
  render: () => (
    <div className="space-y-8">
      <div className="pb-44">
        <OpensItself />
      </div>
      <div className="grid grid-cols-4 items-start gap-4">
        <Input aria-label="An input beside it" defaultValue="An input beside it" />
        <VersionSelector versions={versions} className="w-full" />
        <VersionSelector value="4.1" versions={versions} className="w-full" />
        <VersionSelector value="4.2" versions={versions} className="w-full" />
        <VersionSelector value="long" versions={long} className="w-full" />
        <VersionSelector value="4.2" versions={versions} />
        <div className="flex h-10 items-center gap-2">
          <span className={latestBadgeVariants()}>Latest</span>
          <span className={latestBadgeVariants({ variant: 'accent' })}>Latest</span>
        </div>
      </div>
      <div className="grid grid-cols-4 items-start gap-4">
        <OpenList label="The latest chosen" versions={versions} chosen="4.2" highlighted="4.1" />
        <OpenList label="The latest highlighted" versions={versions} chosen="4.0" highlighted="4.2" />
        <OpenList label="Long rows" versions={long} chosen="long" />
        <OpenList label="Short of room" versions={versions} chosen="4.1" className="max-h-24" />
      </div>
    </div>
  ),
}

/** Every size, disabled, and with a choice missing. */
export const States = {
  render: () => <VersionSelectorExamples section="states" />,
}

/** A brand's own version selector, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex w-[36rem] items-start gap-3"
      style={{
        '--rfr-version-selector-radius': '0px',
        '--rfr-version-selector-height': '3rem',
        '--rfr-version-selector-padding-x': '1rem',
        '--rfr-version-selector-border': 'hsl(var(--foreground))',
        '--rfr-version-selector-border-width': '2px',
        '--rfr-version-selector-shadow': 'none',
        '--rfr-version-selector-badge-bg': 'hsl(var(--foreground))',
        '--rfr-version-selector-badge-fg': 'hsl(var(--background))',
        '--rfr-version-selector-badge-radius': '0px',
        '--rfr-menu-radius': '0px',
        '--rfr-menu-border': 'hsl(var(--foreground))',
        '--rfr-menu-border-width': '2px',
        '--rfr-menu-shadow': 'none',
      } as React.CSSProperties}
    >
      <VersionSelector value="4.2" versions={versions} className="w-1/2" />
      <OpenList label="Versions" versions={versions} chosen="4.2" highlighted="4.1" className="w-1/2!" />
    </div>
  ),
}
