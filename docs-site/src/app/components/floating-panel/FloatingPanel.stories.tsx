import type * as React from 'react'
import { FloatingPanel } from '@refraction-ui/react-floating-panel'
import { VideoTile } from '@refraction-ui/react-video-tile'
import { FloatingPanelExamples } from './examples'

const meta = { title: 'Overlays/FloatingPanel' }
export default meta

export const Basic = { render: () => <FloatingPanelExamples section="basic" /> }
export const MiniCall = { render: () => <FloatingPanelExamples section="call" /> }
export const Controlled = {
  render: () => <FloatingPanelExamples section="controlled" />,
}

/** The panel, laid out in the page instead of in a corner of the screen. */
const inPlace = 'relative! inset-auto! z-auto! transform-none!'

const steps = ['Check the numbers', 'Ask for a second reading', 'Move the date', 'Tell the team', 'Close the old one']

/** Open, collapsed, without a header, with a call, with too much in it, and on a narrow screen. */
export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start gap-8">
      <FloatingPanel label="Notes" header="Notes" className={`${inPlace} w-72`}>
        <p className="px-4 py-3 text-sm text-muted-foreground">
          A small panel that stays put while you work elsewhere on the page.
        </p>
      </FloatingPanel>
      <FloatingPanel label="Collapsed notes" header="Notes" defaultCollapsed className={`${inPlace} w-72`}>
        <p className="px-4 py-3 text-sm">Hidden.</p>
      </FloatingPanel>
      <FloatingPanel label="Untitled" className={`${inPlace} w-48`}>
        <p className="px-4 py-3 text-sm text-muted-foreground">Without a header.</p>
      </FloatingPanel>
      <FloatingPanel label="Design review call" header="Design review · 04:12" className={`${inPlace} w-80`}>
        <div className="p-2">
          <VideoTile name="Design team" speaking />
        </div>
      </FloatingPanel>
      <FloatingPanel
        label="Checklist"
        header="Everything that is left to do before the quarterly planning documents go out"
        className={`${inPlace} h-48 w-72`}
      >
        <ul className="divide-y divide-border px-4 text-sm">
          {steps.map((step) => (
            <li key={step} className="py-2.5">
              {step}
            </li>
          ))}
        </ul>
      </FloatingPanel>
    </div>
  ),
}

/** A brand's own panel, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-start gap-8"
      style={
        {
          '--rfr-floating-panel-radius': '1.25rem',
          // The filled header reaches the edge by itself.
          '--rfr-floating-panel-border-width': '0px',
          '--rfr-floating-panel-header-bg': 'hsl(var(--primary))',
          '--rfr-floating-panel-header-fg': 'hsl(var(--primary-foreground))',
          '--rfr-floating-panel-header-font-weight': '700',
          '--rfr-floating-panel-handle-fg': 'hsl(var(--primary-foreground))',
          '--rfr-floating-panel-handle-radius': '9999px',
          '--rfr-button-ghost-fg': 'hsl(var(--primary-foreground))',
          '--rfr-button-radius': '9999px',
        } as React.CSSProperties
      }
    >
      <FloatingPanel label="Notes" header="Notes" className={`${inPlace} w-72`}>
        <p className="px-4 py-3 text-sm">A small panel that stays put while you work elsewhere on the page.</p>
      </FloatingPanel>
      <FloatingPanel label="Collapsed notes" header="Notes" defaultCollapsed className={`${inPlace} w-72`} />
    </div>
  ),
}
