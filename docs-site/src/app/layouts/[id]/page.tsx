import type { Metadata } from 'next'
import Link from 'next/link'
import type { ReactNode } from 'react'
import { BeforeAndAfter } from '@/components/before-and-after'
import { Breadcrumb } from '@/components/breadcrumb'
import { Icon } from '@/components/icons'
import { Command } from '@/components/layouts/command'
import { GuideBody } from '@/components/layouts/guide-body'
import { GuideText } from '@/components/layouts/guide-text'
import { ScreenCode } from '@/components/layouts/screen-code'
import { Stage } from '@/components/layouts/stage'
import { componentLink, guideOf, guides, hrefOf, placeOf, type Guide } from '../guides'
import { codeOf, textOf } from './sources'

interface Props {
  params: Promise<{ id: string }>
}

export const dynamicParams = false

export const generateStaticParams = () => guides.map(({ id }) => ({ id }))

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { title, summary } = placeOf((await params).id)!.guide
  return { title: `${title} · Refraction UI`, description: summary }
}

function Section({ id, heading, children }: { id: string; heading: string; children: ReactNode }) {
  return (
    <section aria-labelledby={id}>
      <h2 id={id} className="mb-4 scroll-mt-6 text-xl font-semibold tracking-tight text-foreground">
        {heading}
      </h2>
      {children}
    </section>
  )
}

const chip = 'inline-flex min-h-9 items-center rounded-full border border-border px-3.5 text-sm max-sm:min-h-11'
const chipLink = `${chip} text-foreground transition-colors hover:border-foreground/25 hover:bg-muted/50`

function Components({ names }: { names: string[] }) {
  return (
    <ul className="flex flex-wrap gap-2">
      {names.map((name) => {
        const component = componentLink(name)
        return (
          <li key={name}>
            {component ? (
              <Link href={component.href} prefetch={false} className={chipLink}>
                {component.name}
              </Link>
            ) : (
              <span className={`${chip} text-muted-foreground`}>{name}</span>
            )}
          </li>
        )
      })}
    </ul>
  )
}

function Related({ ids }: { ids: string[] }) {
  return (
    <ul className="grid gap-x-10 border-t border-border sm:grid-cols-2">
      {ids.map((id) => {
        const { title, kind } = guideOf(id)!
        return (
          <li key={id} className="border-b border-border">
            <Link
              href={hrefOf({ id })}
              prefetch={false}
              className="group flex min-h-12 items-center gap-3 text-[0.9375rem] font-medium text-foreground transition-colors hover:text-primary-text"
            >
              <span className="flex-1">{title}</span>
              <span className="text-xs font-normal text-muted-foreground">{kind === 'rule' ? 'Rule' : 'Layout'}</span>
              <Icon name="arrow" width={14} height={14} className="text-muted-foreground" />
            </Link>
          </li>
        )
      })}
    </ul>
  )
}

const pageOf = (guide?: Guide) => guide && { name: guide.title, href: hrefOf(guide) }

const note = 'mb-4 max-w-[44rem] text-pretty text-[0.9375rem] leading-relaxed text-muted-foreground'

/** A layout with its live screen, its guide and its code, or a rule for arranging a product. */
export default async function GuidePage({ params }: Props) {
  const { id } = await params
  const { guide, family, previous, next } = placeOf(id)!
  const layout = family?.layouts.find((one) => one.id === id)

  return (
    <>
      <Breadcrumb
        trail={[
          { name: 'Layouts', href: '/layouts/' },
          { name: family?.name ?? 'Arrange a product', href: `/layouts/#${family?.id ?? 'rules'}` },
        ]}
        here={guide.title}
      />
      <header className="mb-8 flex flex-wrap items-end justify-between gap-x-10 gap-y-5">
        <div className="max-w-[46rem]">
          <h1 className="text-3xl font-bold tracking-tight text-foreground">{guide.title}</h1>
          <p className="mt-3 text-pretty text-lg leading-relaxed text-muted-foreground">{guide.summary}</p>
        </div>
        {layout && (
          <a
            href="#code"
            className="inline-flex h-11 items-center rounded-[var(--button-radius)] bg-primary px-5 text-sm font-medium text-primary-foreground transition-colors hover:bg-primary/90"
          >
            Get the code
          </a>
        )}
      </header>
      {layout && family && (
        <div className="mb-14">
          <Stage id={id} title={guide.title} states={layout.states} tint={family.tint} after="guide" />
        </div>
      )}
      {/* The end of the way around the live screen. */}
      <div id="guide" tabIndex={-1} className="scroll-mt-4 focus:outline-none">
        <GuideBody>
          <GuideText guide={id} text={textOf(id)} />
          {guide.components.length > 0 && (
            <Section id="components" heading="Components">
              <Components names={guide.components} />
            </Section>
          )}
          {layout ? (
            <Section id="code" heading="Code">
              <p className={note}>
                One file, with sample data in it. Copy it into your project, and put your own data and links in the place of the sample.
              </p>
              <ScreenCode sources={codeOf(id)} />
              <p className={`mt-6 ${note}`}>In a project that has the library, this prints the guide and the code.</p>
              <Command text={`npx refraction guide ${id}`} />
            </Section>
          ) : (
            <Section id="command" heading="In your project">
              <p className={note}>In a project that has the library, this prints the rule for you or for your coding agent.</p>
              <Command text={`npx refraction guide ${id}`} />
            </Section>
          )}
          {guide.related.length > 0 && (
            <Section id="related" heading="Related">
              <Related ids={guide.related} />
            </Section>
          )}
          <BeforeAndAfter label="Guides before and after" previous={pageOf(previous)} next={pageOf(next)} />
        </GuideBody>
      </div>
    </>
  )
}
