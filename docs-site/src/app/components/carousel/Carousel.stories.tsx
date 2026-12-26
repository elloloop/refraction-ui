import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Carousel,
  CarouselItem,
  CarouselTrigger,
  CarouselContent,
} from '@refraction-ui/react-carousel'

const meta: Meta<typeof Carousel> = {
  title: 'Data Display/Carousel',
  component: Carousel,
  argTypes: {
    type: { control: 'radio', options: ['single', 'multiple'] },
    collapsible: { control: 'boolean' },
  },
  args: {
    type: 'single',
    collapsible: true,
  },
}
export default meta

type Story = StoryObj<typeof Carousel>

const items = [
  {
    value: 'shipping',
    title: 'How long does shipping take?',
    body: 'Orders ship within one business day and arrive in 3–5 business days.',
  },
  {
    value: 'returns',
    title: 'What is your return policy?',
    body: 'Returns are accepted within 30 days of delivery for a full refund.',
  },
  {
    value: 'support',
    title: 'How do I contact support?',
    body: 'Reach our team any time at support@example.com — we reply within a day.',
  },
]

export const Default: Story = {
  args: {
    defaultValue: 'shipping',
  },
  render: (args) => (
    <Carousel {...args} className="w-full max-w-md">
      {items.map((item) => (
        <CarouselItem key={item.value} value={item.value}>
          <CarouselTrigger>{item.title}</CarouselTrigger>
          <CarouselContent>{item.body}</CarouselContent>
        </CarouselItem>
      ))}
    </Carousel>
  ),
}

export const Multiple: Story = {
  args: {
    type: 'multiple',
    defaultValue: ['shipping', 'support'],
  },
  render: (args) => (
    <Carousel {...args} className="w-full max-w-md">
      {items.map((item) => (
        <CarouselItem key={item.value} value={item.value}>
          <CarouselTrigger>{item.title}</CarouselTrigger>
          <CarouselContent>{item.body}</CarouselContent>
        </CarouselItem>
      ))}
    </Carousel>
  ),
}

function Panels({ children, ...props }: React.ComponentProps<typeof Carousel>) {
  return (
    <Carousel {...props}>
      {items.map((item) => (
        <CarouselItem key={item.value} value={item.value}>
          <CarouselTrigger>{item.title}</CarouselTrigger>
          <CarouselContent>{item.body}</CarouselContent>
        </CarouselItem>
      ))}
      {children}
    </Carousel>
  )
}

/** All closed, one open, several open, long words, a panel that cannot be opened, and a narrow one. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-8 md:grid-cols-2">
      <Panels />
      <Panels defaultValue="returns" />
      <Panels type="multiple" defaultValue={['shipping', 'long']}>
        <CarouselItem value="long">
          <CarouselTrigger>
            What happens when a title is so long that it needs a second line next to its arrow?
          </CarouselTrigger>
          <CarouselContent>
            <p>It wraps, and the arrow stays with the first line.</p>
            <ul className="mt-2 list-disc ps-5">
              <li>A panel can hold more than one line of text.</li>
              <li>AWordThatHasNoPlaceToBreakAndIsWiderThanThePanelItStandsInWhichAlsoHappens</li>
            </ul>
          </CarouselContent>
        </CarouselItem>
      </Panels>
      <Panels defaultValue="shipping">
        <CarouselItem value="off">
          <CarouselTrigger disabled>Not answered yet</CarouselTrigger>
          <CarouselContent>Nothing to see.</CarouselContent>
        </CarouselItem>
      </Panels>
      <div className="w-60 rounded-lg border border-border bg-card px-4">
        <Panels defaultValue="support" />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="max-w-md"
      style={{
        '--rfr-carousel-border': 'hsl(var(--primary) / 0.3)',
        '--rfr-carousel-border-width': '2px',
        '--rfr-carousel-padding-y': '1.25rem',
        '--rfr-carousel-font-size': '1rem',
        '--rfr-carousel-font-weight': '650',
        '--rfr-carousel-icon-fg': 'hsl(var(--primary-text, var(--primary)))',
        '--rfr-carousel-icon-size': '1.25rem',
      } as React.CSSProperties}
    >
      <Panels defaultValue="shipping" />
    </div>
  ),
}
