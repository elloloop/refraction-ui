'use client'

import { useRef } from 'react'
import { chooseSiteTheme, siteThemes, useSiteTheme } from '@/lib/site-theme'

/** The themes as the colours of one beam. Each facet is drawn with its theme's own colours and type. */
export function ThemePrism() {
  const active = useSiteTheme()
  // With a pasted theme none of these is checked, and the first one takes the focus.
  const focusable = siteThemes.some(({ key }) => key === active) ? active : siteThemes[0].key
  const group = useRef<HTMLDivElement>(null)

  const onKeyDown = (event: React.KeyboardEvent) => {
    const at = siteThemes.findIndex(({ key }) => key === focusable)
    const step = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[event.key]
    if (!step) return
    event.preventDefault()
    const next = (at + step + siteThemes.length) % siteThemes.length
    chooseSiteTheme(siteThemes[next].key)
    group.current?.querySelectorAll<HTMLElement>('[role="radio"]')[next]?.focus()
  }

  return (
    <div
      ref={group}
      role="radiogroup"
      aria-label="Theme of this page"
      onKeyDown={onKeyDown}
      className="flex h-24 overflow-hidden rounded-[var(--card-radius,var(--radius))] sm:h-36"
    >
      {siteThemes.map(({ key, name }, i) => {
        const checked = key === active
        const first = i === 0
        const last = i === siteThemes.length - 1
        return (
          <button
            key={key}
            type="button"
            role="radio"
            aria-checked={checked}
            tabIndex={key === focusable ? 0 : -1}
            onClick={() => chooseSiteTheme(key)}
            data-theme-sample={key}
            className={`group/facet relative min-w-0 -skew-x-[12deg] overflow-hidden bg-primary text-primary-foreground transition-[flex-grow] duration-300 ease-out focus-visible:z-10 focus-visible:[outline:2px_solid_hsl(var(--primary-foreground))] focus-visible:[outline-offset:-5px] motion-reduce:transition-none ${
              checked ? 'grow-[2.6] sm:max-lg:grow-[2.4] lg:grow-[3] xl:grow-[2.4]' : 'grow'
            } ${first ? (checked ? 'basis-6' : 'basis-6 sm:basis-11 lg:max-xl:basis-6') : last ? 'basis-6' : 'basis-0'} ${first ? '-ml-6' : '-ml-px'} ${last ? '-mr-6' : ''}`}
          >
            <span
              aria-hidden="true"
              className={`absolute inset-y-0 right-0 flex transition-[width] duration-300 ease-out motion-reduce:transition-none ${
                checked
                  ? last
                    ? 'w-[calc(25%+1.5rem)] bg-chart-4 pr-6 sm:w-[calc(40%+1.5rem)] lg:max-xl:w-[calc(25%+1.5rem)]'
                    : 'w-1/4 sm:w-2/5 lg:max-xl:w-1/4'
                  : 'w-1 group-hover/facet:w-4 sm:w-1.5'
              }`}
            >
              <span className="flex-[5] bg-chart-2" />
              <span className="flex-[4] bg-chart-5" />
              <span className="flex-[3] bg-chart-3" />
              <span className="flex-[2] bg-chart-4" />
            </span>
            <span
              className={`absolute inset-y-0 left-0 flex skew-x-[12deg] flex-col justify-end pb-3 text-left sm:pb-4 ${first ? (checked ? 'pl-10 sm:pl-14 lg:max-xl:pl-11' : 'pl-8 sm:pl-9') : 'pl-2 sm:pl-3 lg:max-xl:pl-2'}`}
            >
              <span
                aria-hidden="true"
                className="[font-family:var(--font-heading)] text-xl leading-none [font-weight:var(--heading-weight)] [letter-spacing:var(--heading-letter-spacing)] sm:text-2xl xl:text-[2rem]"
              >
                Aa
              </span>
              <span className={`mt-1.5 text-xs font-medium sm:text-[0.8125rem] ${checked ? '' : 'max-sm:sr-only lg:max-xl:sr-only'}`}>
                {name}
              </span>
            </span>
          </button>
        )
      })}
    </div>
  )
}
