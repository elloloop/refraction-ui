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

const cards = [
  { href: '/components/button', title: 'Button', description: 'Clickable button with variants and states.' },
  { href: '/components/pagination', title: 'Pagination', description: 'Navigate across pages of content.' },
  { href: '/components/mobile-nav', title: 'Mobile Nav', description: 'Collapsible navigation for small screens.' },
]

const book = (
  <svg
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <path d="M12 7v14M12 7a4 4 0 0 0-4-4H2v15h7a3 3 0 0 1 3 3 3 3 0 0 1 3-3h7V3h-6a4 4 0 0 0-4 4Z" />
  </svg>
)

export const Default: Story = {
  args: {
    title: 'Documentation',
    description: 'Guides, API references, and examples for getting started.',
    url: 'docs.example.com',
    icon: book,
  },
}

export const List: Story = {
  render: () => (
    <CardGrid columns={3}>
      {cards.map((card) => (
        <LinkCard key={card.href} {...card} />
      ))}
    </CardGrid>
  ),
}

/** With every part, disabled, around a child, with content of its own, with long text, and with a caller's own classes. */
export const Everything: Story = {
  render: () => (
    <CardGrid columns={2}>
      <LinkCard
        href="#documentation"
        title="Documentation"
        description="Guides, API references, and examples for getting started."
        url="docs.example.com"
        icon={book}
      />
      <LinkCard href="#billing" title="Billing" description="Only the owner can open it." icon={book} disabled />
      <LinkCard asChild>
        <a href="#child">Around the link of a router</a>
      </LinkCard>
      <LinkCard href="#content" className="flex items-center gap-4">
        <span className="min-w-0 flex-1">Content of its own</span>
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
      <LinkCard
        href="#long"
        title="Everything that changed in the shared workspace settings since your last visit"
        description="quarterly-report-final-reviewed-and-approved-by-everybody-2026.pdf and 14 other files were moved."
        url="docs.example.com/a/very/long/address/that/does/not/fit/on/a/single/line/of/this/card"
      />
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
        '--rfr-link-card-icon-fg': 'hsl(var(--primary-text))',
        '--rfr-link-card-title-font-weight': '800',
        '--rfr-link-card-description-fg': 'hsl(var(--foreground))',
        '--rfr-link-card-description-gap': '0.5rem',
      } as React.CSSProperties}
    >
      {cards.map((card) => (
        <LinkCard key={card.href} icon={book} {...card} />
      ))}
    </CardGrid>
  ),
}
