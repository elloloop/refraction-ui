import type { Meta, StoryObj } from '@storybook/react'
import type * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { EmptyState, ConfirmationCard } from '@refraction-ui/react-empty-state'

const meta: Meta<typeof EmptyState> = {
  title: 'Feedback/EmptyState',
  component: EmptyState,
  parameters: {
    layout: 'centered',
  },
  args: {
    title: 'No messages yet',
    description: "When you receive messages, they'll show up here.",
    tone: 'neutral',
    bordered: false,
  },
  argTypes: {
    tone: {
      control: 'select',
      options: ['neutral', 'success', 'warning', 'danger']
    },
    bordered: { control: 'boolean' },
    as: { control: 'select', options: ['h1', 'h2', 'h3', 'h4', 'h5', 'h6'] },
    title: { control: 'text' },
    description: { control: 'text' },
  },
}

export default meta
type Story = StoryObj<typeof meta>

function InboxIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <polyline points="22 12 16 12 14 15 10 15 8 12 2 12" />
      <path d="M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z" />
    </svg>
  )
}

function MailIcon() {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect width="20" height="16" x="2" y="4" rx="2" />
      <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" />
    </svg>
  )
}

export const Default: Story = {
  render: (args) => (
    <EmptyState
      {...args}
      icon={<InboxIcon />}
      actions={<Button>Compose</Button>}
    />
  ),
}

export const Confirmation: StoryObj<typeof ConfirmationCard> = {
  render: (args) => (
    <ConfirmationCard
      {...args}
      icon={<MailIcon />}
      title="Check your email"
      description={
        <>
          We sent a sign-in link to{' '}
          <strong className="text-foreground">jane@example.com</strong>. It
          expires in 10 minutes.
        </>
      }
      actions={
        <>
          <Button variant="outline">Resend</Button>
          <Button>Open email app</Button>
        </>
      }
      className="max-w-sm"
    />
  ),
  args: {
    tone: 'success',
    bordered: true,
  },
}

const long = 'quarterly-summary-with-a-very-long-name-that-does-not-break-anywhere.pdf'

/** Every tone with everything, then each part left out, then the bordered card and long words in a narrow one. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-4">
      <div className="grid grid-cols-2">
        <EmptyState
          icon={<InboxIcon />}
          title="No messages yet"
          description="When you receive messages, they'll show up here."
          actions={<Button>Compose</Button>}
        />
        <EmptyState
          icon={<MailIcon />}
          tone="success"
          title="All caught up"
          description="You have answered every request."
          actions={<Button variant="outline">See the archive</Button>}
        />
        <EmptyState
          icon={<InboxIcon />}
          tone="warning"
          title="Storage almost full"
          description="Free up room, or choose a bigger plan to keep receiving mail with attachments."
          actions={
            <>
              <Button variant="outline">Free up room</Button>
              <Button>See plans</Button>
            </>
          }
        />
        <EmptyState
          icon={<InboxIcon />}
          tone="danger"
          title="Could not load messages"
          description="Check your connection and try again."
          actions={<Button variant="outline">Try again</Button>}
        />
      </div>
      <div className="grid grid-cols-3 items-start gap-4">
        <EmptyState bordered as="h1" title="Only a title" />
        <EmptyState bordered title="No results" description="Try a different search." />
        <EmptyState
          bordered
          icon={<InboxIcon />}
          title={long}
          description={`${long} could not be opened.`}
          actions={
            <>
              <Button variant="outline">Choose another file</Button>
              <Button>Try again</Button>
            </>
          }
        />
      </div>
    </div>
  ),
}

/** A brand's own empty state, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-md"
      style={{
        '--rfr-empty-state-bg': 'hsl(var(--primary-soft))',
        '--rfr-empty-state-border': 'transparent',
        '--rfr-empty-state-radius': '2rem',
        '--rfr-empty-state-padding-y': '3.5rem',
        '--rfr-empty-state-icon-size': '4.5rem',
        '--rfr-empty-state-icon-radius': '1.25rem',
        '--rfr-empty-state-icon-bg': 'hsl(var(--primary))',
        '--rfr-empty-state-icon-fg': 'hsl(var(--primary-foreground))',
        '--rfr-empty-state-icon-gap': '1.5rem',
        '--rfr-empty-state-title-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-empty-state-title-font-size': '1.5rem',
        '--rfr-empty-state-title-font-weight': '700',
        '--rfr-empty-state-description-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-empty-state-description-font-size': '1rem',
        '--rfr-empty-state-description-width': '16rem',
      } as React.CSSProperties}
    >
      <EmptyState
        bordered
        icon={<InboxIcon />}
        title="No messages yet"
        description="When you receive messages, they'll show up here."
        actions={<Button>Compose</Button>}
      />
    </div>
  ),
}
