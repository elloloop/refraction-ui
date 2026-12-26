import type * as React from 'react'
import { Toast, Toaster, type ToastEntry } from '@refraction-ui/react-toast'
import { ToastExamples, ToastActionExamples } from './examples'

const meta = { title: 'Feedback/Toast' }
export default meta

export const Default = { render: () => <ToastExamples /> }

export const TitleAndAction = {
  render: () => (
    <>
      <ToastActionExamples />
      <Toaster />
    </>
  ),
}

const variants = ['default', 'success', 'error', 'warning'] as const
const nothing = () => {}

const entry = (part: Partial<ToastEntry>): ToastEntry => ({
  id: 'story',
  message: 'Saved to your drafts.',
  variant: 'default',
  duration: 0,
  createdAt: 0,
  ...part,
})

const long =
  'The file https://example.com/reports/2026/quarterly-summary-with-a-very-long-name-that-does-not-break.pdf could not be uploaded because it is larger than 25 MB.'

/** Every variant with and without a title and an action, long text, and no dismiss button. */
export const Everything = {
  render: () => (
    <div className="grid max-w-4xl grid-cols-2 items-start gap-4">
      {variants.map((variant) => (
        <div key={variant} className="max-w-sm space-y-2">
          <Toast entry={entry({ variant })} onDismiss={nothing} />
          <Toast entry={entry({ variant, message: 'Draft deleted.', action: { label: 'Undo', onClick: nothing } })} onDismiss={nothing} />
          <Toast
            entry={entry({ variant, title: 'Quarterly report', message: 'Everyone in the workspace can see your changes now.' })}
            onDismiss={nothing}
          />
          <Toast
            entry={entry({ variant, title: 'Upload', message: long, action: { label: 'Try again', onClick: nothing } })}
            onDismiss={nothing}
          />
          <Toast entry={entry({ variant, message: 'Without a dismiss button.' })} />
        </div>
      ))}
    </div>
  ),
}

/** Another icon in place of the one of the variant, one where there was none, and no icon. */
export const Icons = {
  render: () => {
    const star = (
      <svg viewBox="0 0 24 24" fill="currentColor">
        <path d="m12 2 3 7 7.5.6-5.7 4.9 1.8 7.5L12 18l-6.6 4 1.8-7.5L1.5 9.6 9 9z" />
      </svg>
    )
    return (
      <div className="max-w-sm space-y-2">
        <Toast entry={entry({ variant: 'success', icon: star })} onDismiss={nothing} />
        <Toast entry={entry({ icon: star, title: 'New', message: 'Reports can be shared now.' })} onDismiss={nothing} />
        <Toast entry={entry({ variant: 'error', icon: false, message: 'Error: the report was not saved.' })} onDismiss={nothing} />
      </div>
    )
  },
}

/** A brand's own toast, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-sm space-y-2"
      style={{
        '--rfr-toast-bg': 'hsl(var(--foreground))',
        '--rfr-toast-fg': 'hsl(var(--background))',
        '--rfr-toast-description-fg': 'hsl(var(--background))',
        '--rfr-toast-success-bg': 'transparent',
        '--rfr-toast-success-fg': 'hsl(var(--background))',
        '--rfr-toast-icon-size': '1.5rem',
        '--rfr-toast-border-width': '0px',
        '--rfr-toast-radius': '0px',
        '--rfr-toast-padding-x': '1.25rem',
        '--rfr-toast-padding-y': '1.25rem',
        '--rfr-toast-title-font-weight': '700',
        '--rfr-toast-action-border': 'hsl(var(--background))',
        '--rfr-toast-action-bg-hover': 'hsl(var(--background) / 0.15)',
        '--rfr-toast-close-fg': 'hsl(var(--background))',
        '--rfr-toast-close-fg-hover': 'hsl(var(--background))',
        '--rfr-toast-close-bg-hover': 'hsl(var(--background) / 0.15)',
        '--rfr-button-radius': '0px',
      } as React.CSSProperties}
    >
      <Toast entry={entry({ message: 'Draft deleted.', action: { label: 'Undo', onClick: nothing } })} onDismiss={nothing} />
      <Toast entry={entry({ variant: 'success', title: 'Published', message: 'Everyone in the workspace can see your changes now.' })} onDismiss={nothing} />
    </div>
  ),
}
