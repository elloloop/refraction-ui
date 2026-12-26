import * as React from 'react'
import { Snackbar, type SnackbarProps } from '@refraction-ui/react-snackbar'
import { SnackbarExamples } from './examples'

const meta = { title: 'Feedback/Snackbar' }
export default meta

export const WithAnAction = { render: () => <SnackbarExamples section="action" /> }
export const MessageOnly = { render: () => <SnackbarExamples section="plain" /> }

const nothing = () => {}

/** A small page of its own, so that the bar sits at its corner and not at the window's. */
function Page({ className = '', ...bar }: Pick<SnackbarProps, 'message' | 'actionLabel' | 'style'> & { className?: string }) {
  const [page, setPage] = React.useState<HTMLDivElement | null>(null)
  return (
    <div ref={setPage} className={`relative overflow-hidden rounded-lg border border-border bg-background [transform:translateZ(0)] ${className}`}>
      {page && <Snackbar open duration={0} container={page} onAction={nothing} onClose={nothing} {...bar} />}
    </div>
  )
}

/** With and without an action, with text that wraps, and with a word too long for its line. */
export const Everything = {
  render: () => (
    <div className="grid grid-cols-2 gap-4">
      <Page className="h-28" message="Message sent" />
      <Page className="h-28" message="3 items archived" actionLabel="Undo" />
      <Page className="h-36" message="The conversation with the whole design team was moved to the archive and is muted until Monday." actionLabel="Undo" />
      <Page className="h-36" message="https://example.com/reports/2026/quarterly-summary-with-a-very-long-name-that-does-not-break.pdf was deleted" actionLabel="Bring it back" />
    </div>
  ),
}

/** A brand's own snackbar, from custom properties alone. */
export const Branded = {
  render: () => (
    <Page
      className="h-28"
      message="3 items archived"
      actionLabel="Undo"
      style={{
        '--rfr-snackbar-bg': 'hsl(var(--foreground))',
        '--rfr-snackbar-fg': 'hsl(var(--background))',
        '--rfr-snackbar-border-width': '0px',
        '--rfr-snackbar-radius': 'var(--radius-pill)',
        '--rfr-snackbar-padding-x': '1.5rem',
        '--rfr-snackbar-action-fg': 'hsl(var(--background))',
        '--rfr-snackbar-action-font-weight': '700',
        '--rfr-snackbar-action-bg-hover': 'hsl(var(--background) / 0.15)',
        '--rfr-snackbar-dismiss-fg': 'hsl(var(--background))',
        '--rfr-snackbar-dismiss-fg-hover': 'hsl(var(--background))',
        '--rfr-snackbar-dismiss-bg-hover': 'hsl(var(--background) / 0.15)',
        '--rfr-button-radius': 'var(--radius-pill)',
      } as React.CSSProperties}
    />
  ),
}
