import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { LinkCard } from '@refraction-ui/react-link-card'
import { CardGrid } from '@refraction-ui/react-card-grid'

const meta: Meta<typeof LinkCard> = {
  title: 'Data Display/LinkCard',
  component: LinkCard,
  args: {
    href: 'https://refraction-ui.dev/docs',
    className: 'max-w-sm',
  },
  argTypes: {
    href: { control: 'text' },
    className: { control: 'text' },
  },
}
export default meta

type Story = StoryObj<typeof LinkCard>

function Words({ title, body }: { title: string; body: string }) {
  return (
    <>
      <span className="block font-semibold leading-snug">{title}</span>
      <span className="mt-1 block text-sm leading-normal text-muted-foreground">{body}</span>
    </>
  )
}

const cards = [
  { href: '/components/button', title: 'Button', body: 'Clickable button with variants and states.' },
  { href: '/components/pagination', title: 'Pagination', body: 'Navigate across pages of content.' },
  { href: '/components/mobile-nav', title: 'Mobile Nav', body: 'Collapsible navigation for small screens.' },
]

export const Default: Story = {
  render: (args) => (
    <LinkCard {...args}>
      <Words title="Documentation" body="Guides, API references, and examples for getting started." />
    </LinkCard>
  ),
}

export const List: Story = {
  render: () => (
    <CardGrid columns={3}>
      {cards.map((c) => (
        <LinkCard key={c.href} href={c.href}>
          <Words title={c.title} body={c.body} />
        </LinkCard>
      ))}
    </CardGrid>
  ),
}

/** As an anchor, around a child, with an icon, with long text, and with a caller's own classes. */
export const Everything: Story = {
  render: () => (
    <CardGrid columns={2}>
      <LinkCard href="#documentation">
        <Words title="Documentation" body="Guides, API references, and examples for getting started." />
      </LinkCard>
      <LinkCard asChild>
        <a href="#child">
          <Words title="Around a child" body="The same card on a router's own link." />
        </a>
      </LinkCard>
      <LinkCard href="#icon" className="flex items-center gap-4">
        <span className="min-w-0 flex-1">
          <Words title="Release notes" body="What changed this month." />
        </span>
        <svg
          viewBox="0 0 16 16"
          className="size-4 shrink-0 text-muted-foreground"
          fill="none"
          stroke="currentColor"
          strokeWidth="1.5"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
        >
          <path d="M6 3.5 10.5 8 6 12.5" />
        </svg>
      </LinkCard>
      <LinkCard href="#long">
        <Words
          title="Everything that changed in the shared workspace settings since your last visit"
          body="quarterly-report-final-reviewed-and-approved-by-everybody-2026.pdf and 14 other files were moved."
        />
      </LinkCard>
      <LinkCard href="#own" className="border-0 bg-secondary p-4 text-secondary-foreground shadow-none">
        <span className="block text-sm font-medium">In a caller's own classes</span>
      </LinkCard>
    </CardGrid>
  ),
}

/** A brand's own link card, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <CardGrid
      columns={3}
      style={{
        '--rfr-card-grid-gap': '1.5rem',
        '--rfr-link-card-radius': '0px',
        '--rfr-link-card-border-width': '0px 0px 0px 4px',
        '--rfr-link-card-border': 'hsl(var(--foreground))',
        '--rfr-link-card-border-hover': 'hsl(var(--primary))',
        '--rfr-link-card-bg': 'hsl(var(--secondary))',
        '--rfr-link-card-bg-hover': 'hsl(var(--secondary))',
        '--rfr-link-card-fg': 'hsl(var(--foreground))',
        '--rfr-link-card-shadow': 'none',
        '--rfr-link-card-shadow-hover': 'none',
        '--rfr-link-card-padding': '1rem 1.25rem',
      } as React.CSSProperties}
    >
      {cards.map((c) => (
        <LinkCard key={c.href} href={c.href}>
          <span className="block font-semibold leading-snug">{c.title}</span>
          <span className="mt-1 block text-sm leading-normal">{c.body}</span>
        </LinkCard>
      ))}
    </CardGrid>
  ),
}
