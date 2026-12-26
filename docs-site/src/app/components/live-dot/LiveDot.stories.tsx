import type * as React from 'react'
import { LiveDot, LIVE_DOT_COLORS, LIVE_DOT_SIZES } from '@refraction-ui/react-live-dot'
import { LiveDotExamples } from './examples'

const meta = { title: 'Feedback/LiveDot' }
export default meta

export const Basic = { render: () => <LiveDotExamples section="basic" /> }
export const Colors = { render: () => <LiveDotExamples section="colors" /> }
export const Sizes = { render: () => <LiveDotExamples section="sizes" /> }
export const InContext = {
  render: () => <LiveDotExamples section="in-context" />,
}
export const Standalone = {
  render: () => <LiveDotExamples section="standalone" />,
}

/** Every colour and size, breathing and still. */
export const Everything = {
  render: () => (
    <div className="space-y-4">
      {LIVE_DOT_COLORS.map((color) => (
        <div key={color} className="flex items-center gap-6">
          <span className="w-24 text-sm">{color}</span>
          {LIVE_DOT_SIZES.map((size) => <LiveDot key={size} color={color} size={size} />)}
          {LIVE_DOT_SIZES.map((size) => <LiveDot key={size} color={color} size={size} live={false} />)}
        </div>
      ))}
      <LiveDot size={1.5} color="info" label="A size of its own" />
    </div>
  ),
}

/** A brand's own dot, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex items-center gap-8 text-sm font-medium"
      style={{
        '--rfr-live-dot-bg': 'hsl(var(--primary))',
        '--rfr-live-dot-destructive-bg': 'hsl(var(--tertiary, var(--foreground)))',
        '--rfr-live-dot-radius': '2px',
        '--rfr-live-dot-size': '0.75rem',
        '--rfr-live-dot-duration': '2.4s',
      } as React.CSSProperties}
    >
      <span className="inline-flex items-center gap-2.5"><LiveDot />On air</span>
      <span className="inline-flex items-center gap-2.5"><LiveDot color="destructive" />Recording</span>
      <span className="inline-flex items-center gap-2.5"><LiveDot live={false} />Off air</span>
    </div>
  ),
}
