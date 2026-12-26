import * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { FeedbackDialog, FeedbackButton, type FeedbackDialogProps } from '@refraction-ui/react-feedback-dialog'

const meta: Meta<typeof FeedbackDialog> = {
  title: 'Feedback/FeedbackDialog',
  component: FeedbackDialog,
  parameters: {
    layout: 'centered',
  },
  args: {
  },
  argTypes: {
    onSubmit: { action: 'submitted' },
  },
}

export default meta
type Story = StoryObj<typeof meta>

export const Default: Story = {
  render: (args) => (
    <FeedbackDialog {...args}>
      <FeedbackButton>Send Feedback</FeedbackButton>
    </FeedbackDialog>
  ),
}

/** The open dialog, laid out in place instead of over the page. */
const inPlace = 'relative! inset-auto! translate-none!'

/** A dialog somebody has written in and sent. */
function Sent({ comment, ...props }: FeedbackDialogProps & { comment: string }) {
  const host = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    const field = host.current?.querySelector('textarea')
    if (!field) return
    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')?.set?.call(field, comment)
    field.dispatchEvent(new Event('input', { bubbles: true }))
    const frame = requestAnimationFrame(() => {
      host.current?.querySelector<HTMLButtonElement>('button:last-child')?.click()
    })
    return () => cancelAnimationFrame(frame)
  }, [comment])
  return (
    <div ref={host}>
      <FeedbackDialog open {...props} />
    </div>
  )
}

const never = () => new Promise<void>(() => {})
const refused = () => Promise.reject(new Error('refused'))

/** Empty, being sent, not sent, sent, for a video, and on a narrow page; and the button that opens it. */
export const Everything: Story = {
  parameters: { layout: 'padded' },
  render: () => (
    <div className="space-y-8">
      <div className="flex flex-wrap items-center gap-3">
        <FeedbackButton />
        <FeedbackButton disabled>Send Feedback</FeedbackButton>
        <FeedbackButton className="bg-muted text-foreground">With a class of its own</FeedbackButton>
      </div>
      <div className="flex flex-wrap items-start gap-8">
        <FeedbackDialog open withOverlay={false} className={`${inPlace} w-96!`} />
        <Sent
          comment="Search finds the right file, but it takes a few seconds on large projects."
          onSubmit={never}
          withOverlay={false} className={`${inPlace} w-96!`}
        />
        <Sent
          comment="Search finds the right file, but it takes a few seconds on large projects."
          onSubmit={refused}
          withOverlay={false} className={`${inPlace} w-96!`}
        />
      </div>
      <FeedbackDialog open type="video" withOverlay={false} className={inPlace} />
      <div className="flex flex-wrap items-start gap-8">
        <Sent comment="Thanks for the export." withOverlay={false} className={`${inPlace} w-96!`} />
        <div className="w-64">
          <FeedbackDialog open withOverlay={false} className={`${inPlace} w-full!`} />
        </div>
      </div>
    </div>
  ),
}

/** A brand's own feedback dialog, from custom properties alone. */
export const Branded: Story = {
  parameters: { layout: 'padded' },
  render: () => (
    <div
      className="flex flex-wrap items-start gap-8"
      style={
        {
          '--rfr-feedback-dialog-width': '24rem',
          '--rfr-feedback-dialog-comment-height': '9rem',
          '--rfr-feedback-dialog-field-gap': '1rem',
          '--rfr-feedback-dialog-success-icon-fg': 'hsl(var(--primary))',
          '--rfr-feedback-dialog-success-font-size': '1.25rem',
          '--rfr-feedback-dialog-success-font-weight': '700',
          '--rfr-dialog-radius': '0px',
          '--rfr-dialog-border': 'hsl(var(--primary))',
          '--rfr-dialog-border-width': '2px',
          '--rfr-dialog-title-font-weight': '800',
          '--rfr-textarea-radius': '0px',
          '--rfr-input-radius': '0px',
          '--rfr-button-radius': '0px',
          '--rfr-textarea-border': 'hsl(var(--primary))',
          '--rfr-input-border': 'hsl(var(--primary))',
        } as React.CSSProperties
      }
    >
      <FeedbackDialog open withOverlay={false} className={inPlace} />
      <Sent comment="Lovely." withOverlay={false} className={inPlace} />
    </div>
  ),
}
