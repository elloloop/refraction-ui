'use client'

import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { HighlightText } from '@refraction-ui/react-highlight-text'
import { hrefOf, type CatalogComponent, type CatalogMatch } from '@/app/components/catalog'
import { LivePreview } from './live-preview'

const spans = {
  plain: '',
  wide: 'sm:col-span-2',
  lead: 'sm:col-span-2 lg:row-span-2',
}

/** A light band of the chart colours along the foot of the stage, as light leaves a prism. */
function Band() {
  return (
    <span
      aria-hidden="true"
      className="absolute inset-x-0 bottom-0 flex h-[3px] origin-left scale-x-0 transition-transform duration-300 ease-out group-focus-within:scale-x-100 group-hover:scale-x-100 motion-reduce:transition-none"
    >
      <span className="flex-[5] bg-primary" />
      <span className="-ml-px flex-[3] -skew-x-[40deg] bg-chart-5" />
      <span className="-ml-px flex-[2] -skew-x-[40deg] bg-chart-2" />
      <span className="-ml-px flex-[2] -skew-x-[40deg] bg-chart-3" />
      <span className="-ml-px flex-1 -skew-x-[40deg] bg-chart-4" />
    </span>
  )
}

interface TileProps {
  component: CatalogComponent
  /** Puts a large tile at the end of the row. */
  right?: boolean
  /** Set in search results: what to mark, and why the component is here. */
  found?: { terms: string[]; because?: CatalogMatch['because']; category: string }
}

export function Tile({ component, right, found }: TileProps) {
  const router = useRouter()
  const href = hrefOf(component)
  const size = found ? 'plain' : (component.size ?? 'plain')
  const prefetch = () => router.prefetch(href)

  return (
    <li
      className={`group relative flex min-w-0 flex-col ${size === 'plain' ? 'max-sm:w-[17.5rem]' : 'max-sm:w-[min(21rem,calc(100vw-3.5rem))]'} max-sm:shrink-0 max-sm:in-data-[layout=list]:w-auto ${spans[size]} ${size === 'lead' && right ? 'lg:col-start-2 xl:col-start-3' : ''}`}
      onPointerEnter={prefetch}
      onFocus={prefetch}
    >
      <div
        data-size={size}
        data-side={right ? 'right' : undefined}
        style={{ '--tint': `var(--chart-${component.tint})` } as React.CSSProperties}
        className={`stage relative min-h-56 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border transition-colors duration-200 group-focus-within:border-foreground/25 group-hover:border-foreground/25 motion-reduce:transition-none ${size === 'lead' ? 'max-sm:h-56 sm:flex-1 sm:max-lg:min-h-[28rem]' : 'h-56'}`}
      >
        <LivePreview component={component} size={size} />
        <Band />
      </div>
      <div className="px-0.5 pt-3">
        <h3 className="text-[0.9375rem] font-semibold leading-snug tracking-[-0.01em] text-foreground">
          <Link
            href={href}
            prefetch={false}
            data-tile=""
            className="after:absolute after:inset-0 after:rounded-[var(--card-radius,var(--radius))] focus-visible:outline-none focus-visible:after:[outline:2px_solid_hsl(var(--ring))] focus-visible:after:[outline-offset:4px]"
          >
            {found ? <HighlightText text={component.name} query={found.terms} /> : component.name}
          </Link>
        </h3>
        <p className="mt-0.5 text-pretty text-sm leading-snug text-muted-foreground">
          {found ? <HighlightText text={component.about} query={found.terms} /> : component.about}
        </p>
        {found && (
          <p className="mt-1.5 text-xs text-muted-foreground">
            {found.because && found.because !== found.category ? (
              <>
                Also called <HighlightText text={found.because} query={found.terms} />
              </>
            ) : (
              <>
                In <HighlightText text={found.category} query={found.because ? found.terms : []} />
              </>
            )}
          </p>
        )}
      </div>
    </li>
  )
}
