'use client'

import * as React from 'react'
import { Collapsible, CollapsibleTrigger, CollapsibleContent } from '@refraction-ui/react-collapsible'

interface CollapsibleExamplesProps {
  section: 'basic' | 'more'
}

/** Points down, and up while the trigger it stands in is open. */
export function Chevron() {
  return (
    <svg
      width="16"
      height="16"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className="shrink-0 text-muted-foreground transition-[rotate] motion-reduce:transition-none [[data-state=open]>&]:rotate-180"
    >
      <path d="m6 9 6 6 6-6" />
    </svg>
  )
}

/** A card whose header opens and closes what is below it. */
export function CollapsibleCard({
  title,
  children,
  ...props
}: Omit<React.ComponentProps<typeof Collapsible>, 'className'> & { title: string }) {
  return (
    <Collapsible {...props} className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <CollapsibleTrigger className="flex w-full items-center justify-between gap-3 rounded-[var(--card-radius,var(--radius))] px-4 py-3 text-sm font-medium text-foreground transition-colors enabled:hover:bg-accent/50">
        {title}
        <Chevron />
      </CollapsibleTrigger>
      <CollapsibleContent>
        <div className="px-4 pb-4 pt-1 text-sm leading-relaxed text-muted-foreground">{children}</div>
      </CollapsibleContent>
    </Collapsible>
  )
}

const LINES = [
  { name: 'Canvas tote bag', price: '$24.00' },
  { name: 'Ceramic mug, set of two', price: '$32.00' },
  { name: 'Linen notebook', price: '$14.00' },
  { name: 'Brass pencil', price: '$18.00' },
  { name: 'Gift wrapping', price: '$4.00' },
]

function OrderLines({ lines }: { lines: typeof LINES }) {
  return (
    <ul>
      {lines.map(({ name, price }) => (
        <li key={name} className="flex justify-between gap-4 border-b border-border px-4 py-3 text-sm">
          <span className="text-foreground">{name}</span>
          <span className="tabular-nums text-muted-foreground">{price}</span>
        </li>
      ))}
    </ul>
  )
}

function Order() {
  const [open, setOpen] = React.useState(false)
  return (
    <Collapsible
      open={open}
      onOpenChange={setOpen}
      className="rounded-[var(--card-radius,var(--radius))] border border-border bg-background"
    >
      <OrderLines lines={LINES.slice(0, 2)} />
      <CollapsibleContent>
        <OrderLines lines={LINES.slice(2)} />
      </CollapsibleContent>
      <CollapsibleTrigger className="flex w-full items-center justify-center gap-2 rounded-b-[var(--card-radius,var(--radius))] px-4 py-3 text-sm font-medium text-foreground transition-colors hover:bg-accent/50">
        {open ? 'Show fewer' : `Show ${LINES.length - 2} more items`}
        <Chevron />
      </CollapsibleTrigger>
    </Collapsible>
  )
}

export function CollapsibleExamples({ section }: CollapsibleExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      <div className="mx-auto grid max-w-md gap-3">
        {section === 'more' ? (
          <Order />
        ) : (
          <>
            <CollapsibleCard title="Shipping address" defaultOpen>
              221 Harbour Street
              <br />
              Flat 4, second floor
            </CollapsibleCard>
            <CollapsibleCard title="Delivery instructions">
              Leave the parcel with a neighbour when nobody is in.
            </CollapsibleCard>
          </>
        )}
      </div>
    </div>
  )
}
