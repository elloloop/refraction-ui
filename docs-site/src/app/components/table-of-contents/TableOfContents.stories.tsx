import * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { TableOfContents } from '@refraction-ui/react-table-of-contents'
import { TableOfContentsDemo } from './examples'

const meta: Meta<typeof TableOfContents> = {
  title: 'Navigation/TableOfContents',
  component: TableOfContents,
  tags: ['autodocs'],
}

export default meta
type Story = StoryObj<typeof TableOfContents>

export const Default: Story = {
  render: () => <TableOfContentsDemo id="default" />,
}

/** The headings on their own, for the contents beside them. */
function Contents({ id, headings }: { id: string; headings: { level: 2 | 3 | 4; text: string }[] }) {
  const containerRef = React.useRef<HTMLDivElement | null>(null)
  return (
    <div className="w-56">
      <div ref={containerRef} className="sr-only">
        {headings.map(({ level, text }, index) => {
          const Heading = `h${level}` as const
          return (
            <Heading key={text} id={`${id}-${index}`}>
              {text}
            </Heading>
          )
        })}
      </div>
      <TableOfContents containerRef={containerRef} />
    </div>
  )
}

/** With its article, all three levels, a long heading, and a single entry. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-10">
      <TableOfContentsDemo id="everything" />
      <div className="flex flex-wrap gap-12">
        <Contents
          id="levels"
          headings={[
            { level: 2, text: 'Theming' },
            { level: 3, text: 'Colours' },
            { level: 4, text: 'Light and dark' },
            { level: 4, text: 'Contrast' },
            { level: 3, text: 'Typography' },
            { level: 2, text: 'Accessibility' },
          ]}
        />
        <Contents
          id="long"
          headings={[
            { level: 2, text: 'Moving an existing product to the new tokens without a pause' },
            { level: 3, text: 'What to do about colours that were written by hand' },
            { level: 2, text: 'Next steps' },
          ]}
        />
        <Contents id="single" headings={[{ level: 2, text: 'Overview' }]} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-table-of-contents-border': 'transparent',
        '--rfr-table-of-contents-border-current': 'hsl(var(--primary))',
        '--rfr-table-of-contents-border-width': '3px',
        '--rfr-table-of-contents-fg-current': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-table-of-contents-font-weight-current': '700',
        '--rfr-table-of-contents-font-size': '0.8125rem',
        '--rfr-table-of-contents-padding-y': '0.375rem',
        '--rfr-table-of-contents-indent': '0.75rem',
      } as React.CSSProperties}
    >
      <TableOfContentsDemo id="branded" />
    </div>
  ),
}
