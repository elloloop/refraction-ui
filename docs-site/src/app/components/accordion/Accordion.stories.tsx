import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import {
  Accordion,
  AccordionItem,
  AccordionTrigger,
  AccordionContent,
  type AccordionProps,
} from '@refraction-ui/react-accordion'

const meta: Meta<typeof Accordion> = {
  title: 'Navigation/Accordion',
  component: Accordion,
  argTypes: {
    type: { control: 'radio', options: ['single', 'multiple'] },
    collapsible: { control: 'boolean' },
  },
}
export default meta
type Story = StoryObj<typeof Accordion>

const questions = [
  ['cancel', 'Can I cancel at any time?', 'Yes. Your plan stays active until the end of the month you have paid for, and nothing is charged after that.'],
  ['team', 'How do I add people to my team?', 'Open Settings, choose Members and send an invitation. Each person joins with their own account.'],
  ['data', 'Where is my data kept?', 'In the region you choose when you create the workspace. You can export all of it whenever you like.'],
] as const

function Questions(props: Omit<AccordionProps, 'children'>) {
  return (
    <Accordion collapsible {...props}>
      {questions.map(([value, question, answer]) => (
        <AccordionItem key={value} value={value}>
          <AccordionTrigger>{question}</AccordionTrigger>
          <AccordionContent>{answer}</AccordionContent>
        </AccordionItem>
      ))}
    </Accordion>
  )
}

export const Default: Story = {
  args: {
    type: 'single',
    collapsible: true,
  },
  render: (args) => (
    <div className="mx-auto w-full max-w-lg">
      <Questions {...args} />
    </div>
  ),
}

const icon = (
  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <rect x="3" y="5" width="18" height="14" rx="2" />
    <path d="m3 7 9 6 9-6" />
  </svg>
)

/** Closed, one open, all open; a long heading, one with an icon and a disabled one, in a narrow place. */
export const Everything: Story = {
  render: () => (
    <div className="grid max-w-3xl gap-x-12 gap-y-10 sm:grid-cols-2">
      <Questions />
      <Questions defaultValue="team" />
      <Questions type="multiple" defaultValue={['cancel', 'team', 'data']} />
      <div className="w-64">
        <Accordion type="multiple" defaultValue={['long', 'icon']}>
          <AccordionItem value="long">
            <AccordionTrigger>What happens to the files that people shared with me when I leave a team?</AccordionTrigger>
            <AccordionContent>
              They stay with the team.{' '}
              <a
                href="#files"
                className="rounded-sm text-[color:hsl(var(--primary-text,var(--primary)))] underline underline-offset-4 focus-visible:[outline:2px_solid_hsl(var(--ring))]"
              >
                Read more
              </a>
            </AccordionContent>
          </AccordionItem>
          <AccordionItem value="icon">
            <AccordionTrigger>
              {icon}
              Email
            </AccordionTrigger>
            <AccordionContent>A summary every Monday.</AccordionContent>
          </AccordionItem>
          <AccordionItem value="disabled">
            <AccordionTrigger disabled>Not part of your plan</AccordionTrigger>
            <AccordionContent>Upgrade to change this.</AccordionContent>
          </AccordionItem>
        </Accordion>
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone: items as cards, and large headings in the brand's color. */
export const Branded: Story = {
  render: () => (
    <div className="grid max-w-3xl items-start gap-12 sm:grid-cols-2">
      <div
        style={
          {
            '--rfr-accordion-gap': '0.5rem',
            '--rfr-accordion-border': 'transparent',
            '--rfr-accordion-item-bg': 'hsl(var(--muted))',
            '--rfr-accordion-item-radius': '1rem',
            '--rfr-accordion-trigger-radius': '1rem',
            '--rfr-accordion-trigger-padding-x': '1rem',
            '--rfr-accordion-trigger-padding-y': '0.875rem',
          } as React.CSSProperties
        }
      >
        <Questions defaultValue="cancel" />
      </div>
      <div
        style={
          {
            '--rfr-accordion-border': 'hsl(var(--primary))',
            '--rfr-accordion-border-width': '2px',
            '--rfr-accordion-trigger-font-size': 'var(--font-size-lg,1.125rem)',
            '--rfr-accordion-trigger-font-weight': '700',
            '--rfr-accordion-chevron-fg': 'hsl(var(--primary))',
            '--rfr-accordion-chevron-size': '1.25rem',
            '--rfr-accordion-content-fg': 'hsl(var(--foreground))',
          } as React.CSSProperties
        }
      >
        <Questions defaultValue="team" />
      </div>
    </div>
  ),
}
