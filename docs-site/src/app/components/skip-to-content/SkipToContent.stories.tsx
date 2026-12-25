import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { SkipToContent } from '@refraction-ui/react-skip-to-content'
import { SkipToContentPageDemo } from './examples'

const meta: Meta<typeof SkipToContent> = {
  title: 'Navigation/SkipToContent',
  component: SkipToContent,
  tags: ['autodocs'],
}

export default meta
type Story = StoryObj<typeof SkipToContent>

/** Shows the link without the focus it waits for. */
const shown = 'translate-y-0!'

/** Nothing to see until the first press of Tab. */
export const Default: Story = {
  render: () => (
    <SkipToContentPageDemo targetId="default-content">
      <SkipToContent targetId="default-content" />
    </SkipToContentPageDemo>
  ),
}

/** The link as it looks with the focus, with a label of its own, and in a narrow window. */
export const Everything: Story = {
  render: () => (
    <div className="grid gap-6">
      <SkipToContentPageDemo targetId="everything-content">
        <SkipToContent targetId="everything-content" className={shown} />
      </SkipToContentPageDemo>
      <SkipToContentPageDemo targetId="everything-article">
        <SkipToContent targetId="everything-article" className={shown}>
          Skip to the article
        </SkipToContent>
      </SkipToContentPageDemo>
      <div className="w-60">
        <SkipToContentPageDemo targetId="everything-narrow">
          <SkipToContent targetId="everything-narrow" className={shown}>
            Skip the menu and go to the search results
          </SkipToContent>
        </SkipToContentPageDemo>
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-skip-to-content-bg': 'hsl(var(--primary))',
        '--rfr-skip-to-content-fg': 'hsl(var(--primary-foreground))',
        '--rfr-skip-to-content-border-width': '0px',
        '--rfr-skip-to-content-radius': '9999px',
        '--rfr-skip-to-content-offset': '0.5rem',
        '--rfr-skip-to-content-padding-x': '1.5rem',
        '--rfr-skip-to-content-font-weight': '700',
        '--rfr-skip-to-content-shadow': 'none',
      } as React.CSSProperties}
    >
      <SkipToContentPageDemo targetId="branded-content">
        <SkipToContent targetId="branded-content" className={shown} />
      </SkipToContentPageDemo>
    </div>
  ),
}
