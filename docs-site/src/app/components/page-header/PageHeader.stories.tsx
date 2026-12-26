import type * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { PageHeader } from '@refraction-ui/react-page-header'
import { PageHeaderExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Layout/PageHeader' }
export default meta

export const Basic = { render: () => <PageHeaderExamples section="basic" /> }
export const WithActions = { render: () => <PageHeaderExamples section="with-actions" /> }
export const HeadingLevel = { render: () => <PageHeaderExamples section="heading-level" /> }

const actions = (
  <>
    <Button variant="outline" size="sm">
      Export
    </Button>
    <Button size="sm">Invite member</Button>
  </>
)

/** Every part on its own and together, a long title, and too little room. */
export const Everything = {
  render: () => (
    <div className="grid gap-8">
      <PageHeader title="Projects" />
      <PageHeader title="Projects" actions={actions} />
      <PageHeader title="Members" description="Invite people and choose what they can change." actions={actions} />
      <PageHeader kicker="Settings" title="Members" description="Invite people and choose what they can change." actions={actions} />
      <PageHeader
        kicker="Research"
        title="What people told us about the first week with the product, and what we change because of it"
        description="From 42 conversations between spring and autumn, with the questions we asked and the answers in full."
        actions={actions}
      />
      <div className="w-72 border-s border-border ps-4">
        <PageHeader kicker="Settings" title="Members" description="Invite people and choose what they can change." actions={actions} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-page-header-gap': '1.5rem',
        '--rfr-page-header-text-gap': '0.5rem',
        '--rfr-page-header-kicker-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-page-header-kicker-font-size': '0.75rem',
        '--rfr-page-header-kicker-font-weight': '700',
        '--rfr-page-header-kicker-letter-spacing': '0.12em',
        '--rfr-page-header-title-font-size': '2rem',
        '--rfr-page-header-title-font-weight': '800',
        '--rfr-page-header-description-font-size': '1rem',
      } as React.CSSProperties}
    >
      <PageHeader kicker="Settings" title="Members" description="Invite people and choose what they can change." actions={actions} />
    </div>
  ),
}
