'use client'

import { LinkCard } from '@refraction-ui/react-link-card'
import { CardGrid } from '@refraction-ui/react-card-grid'
import { Glyph, type GlyphName } from '../cast'

interface LinkCardExamplesProps {
  section: 'basic' | 'list'
}

const start: { title: string; body: string; icon: GlyphName; hue: string }[] = [
  { title: 'Getting started', body: 'Install, sign in and make your first project.', icon: 'bolt', hue: 'bg-category-1-wash text-category-1-foreground' },
  { title: 'Invite your team', body: 'Add people and choose what they may change.', icon: 'people', hue: 'bg-category-2-wash text-category-2-foreground' },
  { title: 'Release notes', body: 'What changed this month.', icon: 'gift', hue: 'bg-category-4-wash text-category-4-foreground' },
  { title: 'Settings', body: 'Language, notifications and billing.', icon: 'settings', hue: 'bg-category-3-wash text-category-3-foreground' },
]

const guides = [
  { href: '/components/button', title: 'Button', body: 'Starts an action, in every size and tone.' },
  { href: '/components/pagination', title: 'Pagination', body: 'Moves through the pages of a long list.' },
  { href: '/components/mobile-nav', title: 'Mobile Nav', body: 'A menu that folds away on small screens.' },
]

export function LinkCardExamples({ section }: LinkCardExamplesProps) {
  if (section === 'basic') {
    return (
      <CardGrid columns={2}>
        {start.map(({ title, body, icon, hue }) => (
          <LinkCard key={title} href="#start" className="flex items-center gap-4">
            <span className={`flex size-10 shrink-0 items-center justify-center rounded-[calc(var(--radius)-2px)] ${hue}`}>
              <Glyph name={icon} className="size-5" />
            </span>
            <span className="min-w-0 flex-1">
              <span className="block font-semibold leading-snug">{title}</span>
              <span className="mt-1 block text-sm leading-normal text-muted-foreground">{body}</span>
            </span>
            <Glyph name="arrow" className="size-4 shrink-0 text-muted-foreground" />
          </LinkCard>
        ))}
      </CardGrid>
    )
  }

  return (
    <CardGrid columns={3}>
      {guides.map(({ href, title, body }) => (
        <LinkCard key={href} href={href}>
          <span className="block font-semibold leading-snug">{title}</span>
          <span className="mt-1 block text-sm leading-normal text-muted-foreground">{body}</span>
        </LinkCard>
      ))}
    </CardGrid>
  )
}
