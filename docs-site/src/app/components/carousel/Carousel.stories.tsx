import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Carousel,
  CarouselItem,
  CarouselTrigger,
  CarouselContent,
  type CarouselProps,
} from '@refraction-ui/react-carousel'
import { Scenery, type Scene } from '../scenery'

const meta: Meta<typeof Carousel> = {
  title: 'Data Display/Carousel',
  component: Carousel,
  argTypes: {
    showArrows: { control: 'boolean' },
    showIndicators: { control: 'boolean' },
    indicatorAlignment: {
      control: 'select',
      options: ['top-start', 'top-center', 'top-end', 'bottom-start', 'bottom-center', 'bottom-end'],
    },
    autoPlay: { control: 'boolean' },
    autoPlayInterval: { control: 'number' },
  },
  args: {
    type: 'slides',
    'aria-label': 'Places',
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

const scenes: Scene[] = ['sea', 'dunes', 'forest', 'night']
const slides = scenes.map((scene) => (
  <div key={scene} className="aspect-video">
    <Scenery scene={scene} />
  </div>
))

/** Pages that slide from side to side: with the buttons, the dots, a swipe or the arrow keys. */
export const Default: Story = {
  render: (args) => (
    <div className="w-full max-w-md overflow-hidden rounded-lg">
      <Carousel {...args}>{slides}</Carousel>
    </div>
  ),
}

/** The first, a middle and the last page, dots at a corner, neither buttons nor dots, one page only, and right to left. */
export const Slides: Story = {
  render: () => (
    <div className="grid gap-8 md:grid-cols-2">
      <Carousel type="slides" aria-label="First">{slides}</Carousel>
      <Carousel type="slides" aria-label="Second" defaultPage={1}>{slides}</Carousel>
      <Carousel type="slides" aria-label="Last" defaultPage={3} indicatorAlignment="top-end">{slides}</Carousel>
      <Carousel type="slides" aria-label="Plain" showArrows={false} showIndicators={false}>{slides}</Carousel>
      <Carousel type="slides" aria-label="Only one">{slides[0]}</Carousel>
      <div dir="rtl">
        <Carousel type="slides" aria-label="Right to left" defaultPage={1}>{slides}</Carousel>
      </div>
      <Carousel type="slides" aria-label="By itself" autoPlay>{slides}</Carousel>
      <div className="rounded-lg border border-border bg-card">
        <Carousel type="slides" aria-label="Words">
          <p className="px-14 pb-10 pt-6 text-sm">A short page.</p>
          <p className="px-14 pb-10 pt-6 text-sm">
            A page with more to say, which gives all of them their height, so that nothing below them jumps when a
            reader turns to it.
          </p>
        </Carousel>
      </div>
    </div>
  ),
}

/** The panels of before. Use an Accordion. */
export const Multiple: Story = {
  render: () => <Panels type="multiple" defaultValue={['shipping', 'support']} className="w-full max-w-md" />,
}

function Panels({ children, ...props }: CarouselProps) {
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

/** Slides, and the panels: all closed, one open, several open, long words, a panel that cannot be opened, and a narrow one. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-8 md:grid-cols-2">
      <Carousel type="slides" aria-label="Places" defaultPage={1}>{slides}</Carousel>
      <Carousel type="slides" aria-label="More places" indicatorAlignment="top-start">{slides}</Carousel>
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
      className="max-w-md space-y-6"
      style={{
        '--rfr-carousel-arrow-radius': 'var(--radius)',
        '--rfr-carousel-arrow-inset': '0.75rem',
        '--rfr-carousel-arrow-bg': 'hsl(var(--primary))',
        '--rfr-carousel-arrow-fg': 'hsl(var(--primary-foreground))',
        '--rfr-carousel-arrow-border-width': '0px',
        '--rfr-carousel-indicators-bg': 'transparent',
        '--rfr-carousel-indicator-bg': 'hsl(var(--background) / 0.7)',
        '--rfr-carousel-indicator-bg-active': 'hsl(var(--background))',
        '--rfr-carousel-border': 'hsl(var(--primary) / 0.3)',
        '--rfr-carousel-border-width': '2px',
        '--rfr-carousel-padding-y': '1.25rem',
        '--rfr-carousel-font-size': '1rem',
        '--rfr-carousel-font-weight': '650',
        '--rfr-carousel-icon-fg': 'hsl(var(--primary-text, var(--primary)))',
        '--rfr-carousel-icon-size': '1.25rem',
      } as React.CSSProperties}
    >
      <Carousel type="slides" aria-label="Places" defaultPage={1}>{slides}</Carousel>
      <Panels defaultValue="shipping" />
    </div>
  ),
}
