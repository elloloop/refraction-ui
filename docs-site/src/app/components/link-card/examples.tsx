'use client'

import { LinkCard } from '@refraction-ui/react-link-card'
import { CardGrid } from '@refraction-ui/react-card-grid'
import { Glyph, type GlyphName } from '../cast'

interface LinkCardExamplesProps {
  section: 'basic' | 'list'
}

const start: { title: string; description: string; icon: GlyphName; url?: string; disabled?: boolean }[] = [
  { title: 'Getting started', description: 'Install, sign in and make your first project.', icon: 'bolt' },
  { title: 'Invite your team', description: 'Add people and choose what they may change.', icon: 'people' },
  { title: 'Release notes', description: 'What changed this month.', icon: 'gift', url: 'example.com/releases' },
  { title: 'Billing', description: 'Only the owner of the workspace can open it.', icon: 'settings', disabled: true },
]

const guides: { title: string; body: string; icon: GlyphName; hue: string }[] = [
  { title: 'Getting started', body: 'Install, sign in, first project.', icon: 'bolt', hue: 'bg-category-1-wash text-category-1-foreground' },
  { title: 'Release notes', body: 'What changed this month.', icon: 'gift', hue: 'bg-category-4-wash text-category-4-foreground' },
]

export function LinkCardExamples({ section }: LinkCardExamplesProps) {
  if (section === 'basic') {
    return (
      <CardGrid columns={2}>
        {start.map(({ icon, ...card }) => (
          <LinkCard key={card.title} href="#start" icon={<Glyph name={icon} />} {...card} />
        ))}
      </CardGrid>
    )
  }

  return (
    <CardGrid columns={2}>
      {guides.map(({ title, body, icon, hue }) => (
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
