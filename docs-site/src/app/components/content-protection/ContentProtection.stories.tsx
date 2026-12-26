import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { ContentProtection } from '@refraction-ui/react-content-protection'
import { LockedOffer } from './examples'

const meta: Meta<typeof ContentProtection> = {
  title: 'Feedback/ContentProtection',
  component: ContentProtection,
  args: {
    watermarkText: 'Confidential',
  },
}

export default meta

type Story = StoryObj<typeof ContentProtection>

const surface = 'rounded-lg border border-border bg-card p-6 text-card-foreground'

const Letter = ({ title, lines = 1 }: { title: string; lines?: number }) => (
  <>
    <h3 className="mb-2 text-base font-semibold">{title}</h3>
    {Array.from({ length: lines }, (_, i) => (
      <p key={i} className="mt-2 text-sm text-muted-foreground">
        The price is firm until the end of March and includes delivery to both sites. We ask for an answer in writing.
      </p>
    ))}
  </>
)

export const Default: Story = {
  render: (args) => (
    <ContentProtection {...args} className={surface}>
      <Letter title="Offer to the board" />
    </ContentProtection>
  ),
}

/** Short, long and wide words, a narrow and a low box, on a fill, over a table, and without a watermark. */
export const Everything: Story = {
  render: () => (
    <div className="grid max-w-4xl items-start gap-4 md:grid-cols-2">
      <ContentProtection watermarkText="Draft" className={surface}>
        <Letter title="A short word" lines={3} />
      </ContentProtection>
      <ContentProtection watermarkText="mina@example.com, 24 December 2026, 10:42" className={surface}>
        <Letter title="Who read it, and when" lines={3} />
      </ContentProtection>
      <ContentProtection watermarkText="社外秘" className={surface}>
        <Letter title="A wide script" />
      </ContentProtection>
      <ContentProtection watermarkText="INTERNAL" className="rounded-lg bg-primary p-6 text-primary-foreground [--rfr-content-protection-watermark-fg:hsl(var(--primary-foreground))]">
        <p className="text-sm">On a fill, in the color of its text.</p>
      </ContentProtection>
      <ContentProtection watermarkText="Confidential" className={`${surface} w-40`}>
        <p className="text-sm">A narrow box.</p>
      </ContentProtection>
      <ContentProtection className={surface}>
        <Letter title="No watermark" />
      </ContentProtection>
      <ContentProtection enabled={false} watermarkText="Sample" className={surface}>
        <Letter title="A watermark on text that can be copied" />
      </ContentProtection>
    </div>
  ),
}

/** Locked: with an overlay, with a watermark and a stronger blur, larger than its content, and readable. */
export const Locked: Story = {
  render: () => (
    <div className="grid max-w-4xl items-start gap-4 md:grid-cols-2">
      <LockedOffer />
      <LockedOffer blurSigma={8} watermarkText="Sample" />
      <ContentProtection isLocked overlay={<p className="p-6 text-sm font-medium">An overlay that is higher than the line below it</p>} className="rounded-lg border border-border bg-card text-card-foreground">
        <p className="text-sm">One line.</p>
      </ContentProtection>
      <ContentProtection isLocked blurSigma={0} className={surface}>
        <Letter title="Out of reach, and readable" />
      </ContentProtection>
    </div>
  ),
}

/** Another brand, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <ContentProtection
      watermarkText="Preview copy"
      className={`${surface} max-w-xl`}
      style={
        {
          '--rfr-content-protection-watermark-fg': 'hsl(var(--primary))',
          '--rfr-content-protection-watermark-opacity': '0.14',
          '--rfr-content-protection-watermark-font-size': '1.5rem',
          '--rfr-content-protection-watermark-font-weight': '800',
        } as React.CSSProperties
      }
    >
      <Letter title="Offer to the board" lines={3} />
    </ContentProtection>
  ),
}
