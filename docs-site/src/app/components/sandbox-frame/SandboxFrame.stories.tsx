import * as React from 'react'
import { SandboxFrame } from '@refraction-ui/react-sandbox-frame'
import { SandboxFrameExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Utilities/SandboxFrame' }
export default meta

export const Basic = { render: () => <SandboxFrameExamples section="basic" /> }
export const AutoHeight = {
  render: () => <SandboxFrameExamples section="auto-height" />,
}
export const HostileHtml = {
  render: () => <SandboxFrameExamples section="hostile" />,
}
export const States = {
  render: () => <SandboxFrameExamples section="states" />,
}

const message = `<h2>Your order is on its way</h2>
<p>Hello Mina, two parcels left the warehouse this morning. <a href="https://example.com/track">Follow them</a>.</p>
<hr>
<table width="100%"><tr><td>Desk lamp</td><td align="right">39.00</td></tr><tr><td>Notebook, squared</td><td align="right">6.50</td></tr></table>
<p><code>ORDER-2210</code></p>`

const long = Array.from({ length: 14 }, (_, i) => `<p>Paragraph ${i + 1} of a message that is taller than the frame.</p>`).join('')

/** A document that leaves by itself, which shows the error. */
const leaves = '<meta http-equiv="refresh" content="0"><p>Gone in a moment.</p>'

/** Keeps the loading message by never letting the frame's own document finish. */
function Loading() {
  const ref = React.useRef<HTMLDivElement>(null)
  React.useLayoutEffect(() => {
    // The message goes once the iframe has loaded, so the capture phase keeps that event to itself.
    const node = ref.current
    const stop = (event: Event) => event.stopImmediatePropagation()
    node?.addEventListener('load', stop, true)
    return () => node?.removeEventListener('load', stop, true)
  }, [])
  return (
    <div ref={ref}>
      <SandboxFrame title="Loading message" html="<p>Never shown.</p>" allowScripts maxHeight={120} />
    </div>
  )
}

/** Every state: a message, a short one, a clamped one, one with a long word, loading, and stopped. */
export const Everything = {
  render: () => (
    <div className="grid max-w-3xl items-start gap-4 md:grid-cols-2">
      <SandboxFrame title="Order message" html={message} maxHeight={260} />
      <SandboxFrame title="Long message" html={long} allowScripts maxHeight={260} />
      <SandboxFrame title="Short message" html="<p>Sent. Thank you!</p>" allowScripts />
      <SandboxFrame
        title="Long word"
        html={`<p>https://example.com/${'archive/'.repeat(14)}</p>`}
        allowScripts
      />
      <Loading />
      <SandboxFrame title="Stopped message" html={leaves} allowScripts maxHeight={120} />
      <div className="w-60">
        <SandboxFrame title="Stopped message, narrow" html={leaves} allowScripts maxHeight={120} />
      </div>
    </div>
  ),
}

/** Another brand, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid max-w-3xl items-start gap-4 md:grid-cols-2"
      style={
        {
          '--rfr-sandbox-frame-bg': 'hsl(var(--secondary))',
          '--rfr-sandbox-frame-fg': 'hsl(var(--secondary-foreground))',
          '--rfr-sandbox-frame-link-fg': 'hsl(var(--secondary-foreground))',
          '--rfr-sandbox-frame-border': 'hsl(var(--foreground))',
          '--rfr-sandbox-frame-border-width': '2px',
          '--rfr-sandbox-frame-radius': '0px',
          '--rfr-sandbox-frame-shadow': '6px 6px 0 hsl(var(--foreground))',
          '--rfr-sandbox-frame-padding': '1.5rem',
          '--rfr-sandbox-frame-font-size': '0.875rem',
          '--rfr-sandbox-frame-loading-bg': 'hsl(var(--secondary))',
          '--rfr-sandbox-frame-loading-fg': 'hsl(var(--secondary-foreground))',
          '--rfr-sandbox-frame-footer-bg': 'hsl(var(--foreground))',
          '--rfr-button-ghost-fg': 'hsl(var(--background))',
          '--rfr-sandbox-frame-error-bg': 'hsl(var(--secondary))',
          '--rfr-button-radius': '0px',
        } as React.CSSProperties
      }
    >
      <SandboxFrame title="Order message" html={message} maxHeight={260} />
      <SandboxFrame title="Stopped message" html={leaves} allowScripts maxHeight={120} />
    </div>
  ),
}
