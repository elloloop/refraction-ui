import {
  Carousel,
  CarouselContent,
  CarouselItem,
  CarouselTrigger,
} from '@refraction-ui/react-carousel'

/** What the components page shows for Carousel: questions, one of them open. */
export default function Preview() {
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
