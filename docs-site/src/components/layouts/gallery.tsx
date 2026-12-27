'use client'

import { useRef, type KeyboardEvent } from 'react'
import Link from 'next/link'
import { families, hrefOf, layouts, rules, type Family } from '@/app/layouts/guides'
import { neighbour } from '../gallery/neighbour'
import { ThemePrism } from '../gallery/theme-prism'
import { Icon } from '../icons'
import { Command } from './command'
import { LayoutTile } from './tile'

/** With two columns, the last tile of an odd row takes both. */
export const leavesAGap = ({ layouts }: Family) =>
  layouts.reduce((columns, { size }) => columns + (size === 'wide' || size === 'lead' ? 2 : 1), 0) % 2 === 1

const heading = 'text-2xl tracking-tight text-foreground [font-family:var(--font-heading)]'

function Heading({ id, name, about }: { id: string; name: string; about: string }) {
  return (
    <div className="mb-5 sm:mb-6 sm:flex sm:items-baseline sm:gap-3">
      <h2 id={`${id}-name`} className={`shrink-0 ${heading}`}>
        {name}
      </h2>
      <p className="text-sm text-muted-foreground sm:text-[0.9375rem]">{about}</p>
    </div>
  )
}

function Rules() {
  return (
    <section id="rules" aria-labelledby="rules-name" className="scroll-mt-8 pt-14 sm:pt-20">
      <Heading id="rules" name="Arrange a product" about="What goes where in a product. Decide it before the first screen." />
      <ul className="grid gap-x-12 border-t border-border md:grid-cols-2">
        {rules.map((rule) => (
          <li key={rule.id} className="group relative flex gap-4 border-b border-border py-5">
            <div className="min-w-0 flex-1">
              <h3 className="text-base font-semibold leading-snug tracking-[-0.01em] text-foreground">
                <Link
                  href={hrefOf(rule)}
                  prefetch={false}
                  className="transition-colors after:absolute after:inset-0 after:rounded-[calc(var(--radius)-2px)] group-hover:text-primary-text focus-visible:outline-none focus-visible:after:[outline:2px_solid_hsl(var(--ring))]"
                >
                  {rule.title}
                </Link>
              </h3>
              <p className="mt-1 max-w-[36rem] text-pretty text-[0.9375rem] leading-normal text-muted-foreground">{rule.summary}</p>
            </div>
            <Icon
              name="arrow"
              className="mt-1 shrink-0 text-muted-foreground transition-[transform,color] group-hover:translate-x-1 group-hover:text-foreground motion-reduce:transition-none"
            />
          </li>
        ))}
      </ul>
      <div className="mt-10 grid items-center gap-4 lg:grid-cols-[minmax(0,1fr)_minmax(0,26rem)] lg:gap-12">
        <p className="max-w-[40rem] text-pretty text-[0.9375rem] text-muted-foreground">
          The same guides and code come with the library. In a project that has it, this lists them for you or for your coding agent.
        </p>
        <Command text="npx refraction guide" />
      </div>
    </section>
  )
}

/** Every layout by what people do on it, and then the rules for putting them together. */
export function LayoutGallery() {
  const body = useRef<HTMLDivElement>(null)

  const onKeyDown = (event: KeyboardEvent) => {
    const from = event.target as HTMLElement
    if (!from.matches('[data-tile]') || !event.key.startsWith('Arrow') || event.metaKey || event.ctrlKey || event.altKey) return
    const next = neighbour(from, event.key, Array.from(body.current!.querySelectorAll<HTMLElement>('[data-tile]')))
    if (!next) return
    event.preventDefault()
    next.focus()
  }

  return (
    <div className="mx-auto max-w-[1720px] px-4 pb-24 sm:px-6 lg:px-10">
      <div className="grid items-end gap-6 pb-2 pt-2 sm:pt-4 lg:grid-cols-2 lg:gap-16 lg:pb-8 lg:pt-6">
        {/* Room for two lines, so that a theme with wide letters does not move the page. */}
        <div className="flex min-h-[8.5rem] flex-col justify-end sm:min-h-[10.5rem]">
          <h1 className="text-balance text-[clamp(1.75rem,8.9vw,3.75rem)] leading-[1.06] text-foreground [font-family:var(--font-heading)] lg:text-[2.875rem] xl:text-[3.75rem]">
            Whole screens, ready to copy
          </h1>
          <p className="mt-3 max-w-[36rem] text-balance text-base text-muted-foreground sm:text-lg">
            {layouts.length} layouts and {rules.length} rules for arranging a product. Open one, use it, and take its code.
          </p>
        </div>
        <ThemePrism />
      </div>

      <nav aria-label="On this page" className="-mx-4 overflow-x-auto px-4 [scrollbar-width:none] sm:-mx-6 sm:px-6 lg:mx-0 lg:px-0">
        <ul className="flex w-max gap-2 py-3">
          {[...families, { id: 'rules', name: 'Arrange a product' }].map(({ id, name }) => (
            <li key={id}>
              <a
                href={`#${id}`}
                className="flex h-9 items-center rounded-full border border-border px-3.5 text-sm text-muted-foreground transition-colors hover:border-foreground/25 hover:text-foreground max-sm:h-10"
              >
                {name}
              </a>
            </li>
          ))}
        </ul>
      </nav>

      <div ref={body} onKeyDown={onKeyDown}>
        {families.map((family) => (
          <section
            key={family.id}
            id={family.id}
            aria-labelledby={`${family.id}-name`}
            className="scroll-mt-8 pt-14 first:pt-8 sm:pt-20 sm:first:pt-8"
          >
            <Heading {...family} />
            <ul className="grid gap-x-5 gap-y-9 md:grid-cols-2 xl:grid-cols-3 2xl:gap-x-6">
              {family.layouts.map((layout, i) => (
                <LayoutTile
                  key={layout.id}
                  layout={layout}
                  tint={family.tint}
                  fills={i === family.layouts.length - 1 && leavesAGap(family)}
                />
              ))}
            </ul>
          </section>
        ))}
      </div>
      <Rules />
    </div>
  )
}
