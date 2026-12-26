'use client'

import {
  Carousel,
  CarouselItem,
  CarouselTrigger,
  CarouselContent,
} from '@refraction-ui/react-carousel'
import { Scenery, type Scene } from '../scenery'

interface CarouselExamplesProps {
  section: 'slides' | 'autoplay' | 'single' | 'multiple'
}

const scenes: Scene[] = ['sea', 'dunes', 'forest', 'night']

const quotes = [
  { words: 'The first week felt like the third month.', name: 'Imani, bakery owner' },
  { words: 'We stopped arguing about dates.', name: 'Tomás, stage manager' },
  { words: 'I read one page a day, and that was enough.', name: 'Ines, student' },
]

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

export function CarouselExamples({ section }: CarouselExamplesProps) {
  if (section === 'slides') {
    return (
      <div className="max-w-xl overflow-hidden rounded-xl border border-border">
        <Carousel type="slides" aria-label="Places">
          {scenes.map((scene) => (
            <div key={scene} className="aspect-video">
              <Scenery scene={scene} />
            </div>
          ))}
        </Carousel>
      </div>
    )
  }

  if (section === 'autoplay') {
    return (
      <div className="max-w-xl rounded-xl border border-border bg-card">
        <Carousel type="slides" autoPlay autoPlayInterval={6000} showArrows={false} aria-label="What people say">
          {quotes.map(({ words, name }) => (
            <figure key={name} className="m-0 px-8 pb-12 pt-8 text-center">
              <blockquote className="m-0 text-base font-medium text-foreground">{words}</blockquote>
              <figcaption className="mt-2 text-sm text-muted-foreground">{name}</figcaption>
            </figure>
          ))}
        </Carousel>
      </div>
    )
  }

  if (section === 'multiple') {
    return (
      <div className="max-w-lg rounded-xl border border-border bg-card px-5 py-1">
        <Carousel type="multiple" defaultValue={['shipping', 'support']} className="w-full">
          {items.map((item) => (
            <CarouselItem key={item.value} value={item.value}>
              <CarouselTrigger>{item.title}</CarouselTrigger>
              <CarouselContent>{item.body}</CarouselContent>
            </CarouselItem>
          ))}
        </Carousel>
      </div>
    )
  }

  // single + collapsible
  return (
    <div className="max-w-lg rounded-xl border border-border bg-card px-5 py-1">
      <Carousel type="single" collapsible defaultValue="shipping" className="w-full">
        {items.map((item) => (
          <CarouselItem key={item.value} value={item.value}>
            <CarouselTrigger>{item.title}</CarouselTrigger>
            <CarouselContent>{item.body}</CarouselContent>
          </CarouselItem>
        ))}
      </Carousel>
    </div>
  )
}
