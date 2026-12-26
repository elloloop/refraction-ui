import type * as React from 'react'
import { InfiniteCanvas, type InfiniteCanvasProps } from '@refraction-ui/react-infinite-canvas'
import { InfiniteCanvasExamples } from './examples'

const meta = { title: 'Layout/InfiniteCanvas' }
export default meta

export const Basic = { render: () => <InfiniteCanvasExamples section="basic" /> }
/** A view kept by the page: its buttons take the reader to a place. */
export const TakenSomewhere = {
  render: () => <InfiniteCanvasExamples section="controls" />,
}
export const FitToContent = {
  render: () => <InfiniteCanvasExamples section="fit" />,
}

function Case({ label, ...props }: InfiniteCanvasProps & { label: string }) {
  return (
    <figure className="m-0 space-y-2">
      <figcaption className="text-xs text-muted-foreground">{label}</figcaption>
      <div className="h-48 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border">
        <InfiniteCanvas className="h-full w-full" {...props}>
          <div className="absolute left-6 top-6 w-40 rounded-[var(--radius)] border border-border bg-card p-3 text-sm text-foreground">
            A note with a text that takes two lines
          </div>
        </InfiniteCanvas>
      </div>
    </figure>
  )
}

export const Everything = {
  render: () => (
    <div className="grid gap-6 md:grid-cols-3">
      <Case label="Plain" />
      <Case label="Grid" showGrid />
      <Case label="Grid and controls" showGrid showControls />
      <Case label="Zoomed out as far as it goes" showGrid showControls zoom={0.25} x={40} y={40} />
      <Case label="Zoomed out by half" showGrid showControls zoom={0.5} x={40} y={40} />
      <Case label="Zoomed in as far as it goes" showGrid showControls zoom={4} x={-60} y={-60} />
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="max-w-md"
      style={
        {
          '--rfr-infinite-canvas-bg': 'hsl(var(--muted))',
          '--rfr-infinite-canvas-grid-fg': 'hsl(var(--primary) / 0.5)',
          '--rfr-infinite-canvas-grid-size': '1.5px',
          '--rfr-infinite-canvas-grid-gap': '2rem',
          '--rfr-infinite-canvas-controls-radius': '999px',
          '--rfr-infinite-canvas-controls-bg': 'hsl(var(--primary))',
          '--rfr-infinite-canvas-controls-border': 'transparent',
          '--rfr-infinite-canvas-button-fg': 'hsl(var(--primary-foreground))',
          '--rfr-infinite-canvas-button-radius': '999px',
          '--rfr-infinite-canvas-button-size': '2rem',
        } as React.CSSProperties
      }
    >
      <Case label="A brand’s own canvas" showGrid showControls />
    </div>
  ),
}
