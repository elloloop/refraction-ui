'use client'

import Link from 'next/link'
import { useRouter } from 'next/navigation'
import type { CSSProperties, ReactNode } from 'react'
import { hrefOf, type Layout } from '@/app/layouts/guides'
import { Band } from '../gallery/band'
import type { Device } from './fit'
import { LiveScreen } from './live-screen'

/** The edge of the window or the phone that a screen is seen in. */
function Frame({ device, className, children }: { device: Device; className: string; children: ReactNode }) {
  const phone = device === 'phone'
  return (
    <div
      className={`stage-lift border border-border transition-transform duration-300 ease-out group-focus-within:-translate-y-1 group-hover:-translate-y-1 motion-reduce:transform-none motion-reduce:transition-none ${
        phone ? 'rounded-[1.375rem] bg-card p-[5px]' : 'overflow-hidden rounded-[max(0.375rem,min(var(--radius),0.75rem))]'
      } ${className}`}
    >
      {phone ? <div className="overflow-hidden rounded-[1.0625rem]">{children}</div> : children}
    </div>
  )
}

const pictures: Record<Layout['size'], (id: string) => ReactNode> = {
  plain: (id) => (
    <div className="flex h-full items-center justify-center p-5">
      <Frame device="desktop" className="w-full max-w-[38rem]">
        <LiveScreen id={id} />
      </Frame>
    </div>
  ),
  phone: (id) => (
    <Frame device="phone" className="absolute left-1/2 top-6 -ml-[6.875rem] w-[13.75rem] xl:-ml-[7.75rem] xl:w-[15.5rem]">
      <LiveScreen id={id} device="phone" />
    </Frame>
  ),
  wide: (id) => (
    <>
      <Frame device="desktop" className="m-5 md:m-6 md:w-[66%]">
        <LiveScreen id={id} />
      </Frame>
      <Frame device="phone" className="absolute right-6 top-12 w-[22%] max-md:hidden">
        <LiveScreen id={id} device="phone" />
      </Frame>
    </>
  ),
  lead: (id) => (
    <>
      <Frame device="desktop" className="m-5 md:m-6 md:w-[66%] xl:absolute xl:left-8 xl:top-[8%] xl:m-0 xl:w-[80%]">
        <LiveScreen id={id} />
      </Frame>
      <Frame device="phone" className="absolute right-6 top-12 w-[22%] max-md:hidden xl:bottom-[7%] xl:right-8 xl:top-auto xl:w-[25%]">
        <LiveScreen id={id} device="phone" />
      </Frame>
    </>
  ),
}

const spans: Record<Layout['size'], string> = {
  plain: '',
  phone: '',
  wide: 'md:col-span-2',
  lead: 'md:col-span-2 xl:row-span-2',
}

/** One layout, live, and all of it a link to its page. */
export function LayoutTile({ layout, tint, fills }: { layout: Layout; tint: number; fills?: boolean }) {
  const router = useRouter()
  const href = hrefOf(layout)
  const { id, title, summary, size } = layout
  const prefetch = () => router.prefetch(href)

  return (
    <li
      className={`group relative flex min-w-0 flex-col ${spans[size]} ${fills ? 'md:max-xl:col-span-2' : ''}`}
      onPointerEnter={prefetch}
      onFocus={prefetch}
    >
      <div
        data-size={size}
        style={{ '--tint': `var(--chart-${tint})` } as CSSProperties}
        className={`stage relative flex-1 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border transition-colors duration-200 group-focus-within:border-foreground/25 group-hover:border-foreground/25 motion-reduce:transition-none ${size === 'phone' ? 'min-h-80' : ''}`}
      >
        {pictures[size](id)}
        <Band />
      </div>
      {/* Room for three lines, so that the stages beside each other end on one line. */}
      <div className="px-0.5 pt-3 md:min-h-[6.25rem]">
        <h3 className="text-base font-semibold leading-snug tracking-[-0.01em] text-foreground">
          <Link
            href={href}
            prefetch={false}
            data-tile=""
            className="after:absolute after:inset-0 after:rounded-[var(--card-radius,var(--radius))] focus-visible:outline-none focus-visible:after:[outline:2px_solid_hsl(var(--ring))] focus-visible:after:[outline-offset:4px]"
          >
            {title}
          </Link>
        </h3>
        <p className="mt-0.5 max-w-[34rem] text-pretty text-sm leading-snug text-muted-foreground">{summary}</p>
      </div>
    </li>
  )
}
