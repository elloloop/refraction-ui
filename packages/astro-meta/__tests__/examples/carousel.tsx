import {
  Carousel,
  CarouselContent,
  CarouselItem,
  CarouselTrigger,
} from '@refraction-ui/react-carousel'
import type { Pair } from '../to-astro'

/** The panels, one of them open. */
export default function Panels() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card px-4 py-1">
      <Carousel collapsible defaultValue="returns">
        <CarouselItem value="shipping">
          <CarouselTrigger className="py-2.5">How long does shipping take?</CarouselTrigger>
          <CarouselContent>Three to five business days.</CarouselContent>
        </CarouselItem>
        <CarouselItem value="returns">
          <CarouselTrigger className="py-2.5">Can I send it back?</CarouselTrigger>
          <CarouselContent>Yes, within 30 days, for a full refund.</CarouselContent>
        </CarouselItem>
        <CarouselItem value="support">
          <CarouselTrigger className="py-2.5">How do I reach you?</CarouselTrigger>
          <CarouselContent>By email, day and night.</CarouselContent>
        </CarouselItem>
      </Carousel>
    </div>
  )
}

const pages = ['First', 'Second', 'Third']

/** React puts each page in an element of its own. In Astro each element of the slot is one, and the script shows what turns them. */
export const slides = {
  react: (
    <Carousel type="slides" aria-label="Tour" className="w-80">
      {pages.map((page) => (
        <p key={page} className="p-12">
          {page}
        </p>
      ))}
    </Carousel>
  ),
  astro: (
    <Carousel type="slides" aria-label="Tour" className="w-80">
      {pages.map((page) => (
        <div key={page} className="grid [&>*]:min-w-0">
          <p className="p-12">{page}</p>
        </div>
      ))}
    </Carousel>
  ),
  except: 'button, [class*="--rfr-carousel-indicators-bg"]',
} satisfies Pair
