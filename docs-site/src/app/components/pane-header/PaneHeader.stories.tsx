import type * as React from 'react'
import { PaneHeader } from '@refraction-ui/react-pane-header'
import { ContactAvatar, IconAction, PaneHeaderExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Layout/PaneHeader' }
export default meta

export const Basic = { render: () => <PaneHeaderExamples section="basic" /> }
export const TappableTitle = {
  render: () => <PaneHeaderExamples section="tappable" />,
}
export const SplitView = {
  render: () => <PaneHeaderExamples section="split-view" />,
}
export const Truncation = {
  render: () => <PaneHeaderExamples section="truncation" />,
}

// The header's own line closes the frame.
const frame =
  'overflow-hidden rounded-t-[var(--radius)] border border-b-0 border-border bg-background'
const actions = (
  <>
    <IconAction label="Start call" icon="call" />
    <IconAction label="More options" icon="more" />
  </>
)

/** Every part on its own and together, a title that is a button, a height of its own, and too little room. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-5 sm:grid-cols-2">
      <div className={frame}>
        <PaneHeader title="Inbox" />
      </div>
      <div className={frame}>
        <PaneHeader title="Inbox" subtitle="12 conversations" actions={actions} />
      </div>
      <div className={frame}>
        <PaneHeader title="Ana Ruiz" subtitle="Online" avatar={<ContactAvatar initials="AR" />} actions={actions} />
      </div>
      <div className={frame}>
        <PaneHeader
          leading={<IconAction label="Back" icon="back" />}
          title="Ana Ruiz"
          subtitle="Online"
          avatar={<ContactAvatar initials="AR" />}
          actions={actions}
        />
      </div>
      <div className={frame}>
        <PaneHeader
          title="Design team"
          subtitle="8 members"
          avatar={<ContactAvatar initials="DT" />}
          onTitleClick={() => {}}
          titleHint="Show channel details"
          actions={actions}
        />
      </div>
      <div className={frame}>
        <PaneHeader title="Thread" onTitleClick={() => {}} actions={<IconAction label="Close thread" icon="close" />} />
      </div>
      <div className={frame}>
        <PaneHeader height="4.5rem" title="Ana Ruiz" subtitle="Online" avatar={<ContactAvatar initials="AR" />} />
      </div>
      <div className={`${frame} w-64`}>
        <PaneHeader
          leading={<IconAction label="Back" icon="back" />}
          title="Quarterly planning of the whole product team"
          subtitle="Ana, Ben, Chidi, Dana and 14 others"
          actions={actions}
        />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-md overflow-hidden rounded-[var(--radius)]"
      style={{
        '--pane-header-height': '4rem',
        '--rfr-pane-header-bg': 'hsl(var(--primary))',
        '--rfr-pane-header-fg': 'hsl(var(--primary-foreground))',
        '--rfr-pane-header-subtitle-fg': 'hsl(var(--primary-foreground))',
        '--rfr-pane-header-border-width': '0px',
        '--rfr-pane-header-padding-x': '0.75rem',
        '--rfr-pane-header-title-font-size': '1rem',
        '--rfr-pane-header-title-font-weight': '700',
        '--rfr-pane-header-title-bg-hover': 'hsl(var(--primary-foreground)/0.12)',
        '--rfr-pane-header-title-radius': '9999px',
        '--rfr-pane-header-ring': 'hsl(var(--primary-foreground))',
        '--rfr-button-ghost-fg': 'hsl(var(--primary-foreground))',
        '--rfr-button-ghost-fg-hover': 'hsl(var(--primary-foreground))',
        '--rfr-button-ghost-bg-hover': 'hsl(var(--primary-foreground)/0.12)',
        '--rfr-button-ring': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <PaneHeader
        title="Design team"
        subtitle="8 members"
        avatar={<ContactAvatar initials="DT" />}
        onTitleClick={() => {}}
        actions={actions}
      />
    </div>
  ),
}
