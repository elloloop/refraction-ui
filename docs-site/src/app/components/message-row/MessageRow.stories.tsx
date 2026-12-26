import * as React from 'react'
import { MessageRow, messageRowHighlightVariants } from '@refraction-ui/react-message-row'
import { Badge } from '@refraction-ui/react-badge'
import { MessageRowExamples, Person, QuickReactions, buildActions } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Chat & AI/MessageRow' }
export default meta

export const Basic = { render: () => <MessageRowExamples section="basic" /> }
export const Outgoing = { render: () => <MessageRowExamples section="outgoing" /> }
export const Actions = { render: () => <MessageRowExamples section="actions" /> }
export const Slots = { render: () => <MessageRowExamples section="slots" /> }
export const Tombstone = { render: () => <MessageRowExamples section="tombstone" /> }
export const Highlighted = { render: () => <MessageRowExamples section="highlighted" /> }
export const Gestures = { render: () => <MessageRowExamples section="gestures" /> }

const nothing = () => {}

const long =
  'A message long enough to run over several lines, so the space between them shows, and with a word nobody can break: https://docs.example.dev/guides/messages/rows/and/their/toolbars/in/one/very/long/address/that/never/ends/anywhere\n\nA second paragraph.'

/** Opens the menu of the row around it, as a click does. */
function MenuOpen({ children }: { children: React.ReactNode }) {
  const root = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    root.current?.querySelector<HTMLButtonElement>('[aria-label="More actions"]')?.click()
  }, [])
  return <div ref={root}>{children}</div>
}

/** Each kind of row, at rest, under the pointer, jumped to, and with its toolbar and its menu open. */
export const Everything = {
  render: () => (
    <div className="w-[40rem] max-w-full pb-52">
      <MessageRow
        authorName="Ana Lima"
        avatar={<Person initials="AL" />}
        avatarSize={32}
        timestamp="10:41"
        labels={
          <>
            <Badge variant="secondary">Bot</Badge>
            <span>Forwarded · #releases</span>
          </>
        }
        quote={
          <span>
            <span className="font-medium text-foreground">Ben Ortiz</span> Is the release branch cut?
          </span>
        }
        body={long}
        editedLabel="(edited)"
        status="Read"
      />
      <MessageRow authorName="Ana Lima" avatarSize={32} timestamp="10:42" continuation body="A second message of the same run." />
      <MessageRow
        authorName="A display name that somebody never thought would have to fit beside the time of day in a column"
        avatar={<Person initials="BO" />}
        avatarSize={32}
        timestamp="10:45"
        tombstone
      />
      <div className="relative">
        <span className={messageRowHighlightVariants({ phase: 'on' })} />
        <MessageRow
          authorName="Ben Ortiz"
          avatar={<Person initials="BO" />}
          avatarSize={32}
          timestamp="10:46"
          quote="The message this one answers."
          body="The message somebody jumped to."
          status="Delivered"
        />
      </div>
      <div className="h-6" />
      <div className="[&_[data-message-row-toolbar]]:opacity-100">
        <MessageRow
          authorName="Ana Lima"
          avatar={<Person initials="AL" />}
          avatarSize={32}
          timestamp="11:02"
          body="Every action inline, and quick reactions."
          actions={buildActions(nothing)}
          maxInlineActions={5}
          toolbarLeading={<QuickReactions onReact={nothing} />}
        />
      </div>
      <div className="h-6" />
      <div className="[&_[data-message-row-toolbar]]:opacity-100">
        <MessageRow
          outgoing
          authorName="You"
          avatar={<Person initials="YO" />}
          avatarSize={32}
          timestamp="11:02"
          quote="Every action inline, and quick reactions."
          body={long}
          editedLabel="(edited)"
          status="Read"
          footer={<Badge variant="secondary">2 replies</Badge>}
          actions={buildActions(nothing)}
        />
      </div>
      <div className="h-6" />
      <MenuOpen>
        <MessageRow
          authorName="Ana Lima"
          avatar={<Person initials="AL" />}
          avatarSize={32}
          timestamp="11:03"
          body="The rest of the actions are in the menu."
          actions={buildActions(nothing)}
          maxInlineActions={1}
        />
      </MenuOpen>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="w-[40rem] max-w-full pt-6 [&_[data-message-row-toolbar]]:opacity-100"
      style={{
        '--rfr-message-row-font-size': '1rem',
        '--rfr-message-row-line-height': '1.5rem',
        '--rfr-message-row-meta-font-size': '0.8125rem',
        '--rfr-message-row-bg': 'hsl(var(--muted))',
        '--rfr-message-row-radius': '1rem',
        '--rfr-message-row-padding-y': '0.75rem',
        '--rfr-message-row-avatar-radius': '0.5rem',
        '--rfr-message-row-author-fg': 'hsl(var(--primary-text))',
        '--rfr-message-row-author-font-weight': '700',
        '--rfr-message-row-meta-fg': 'hsl(var(--foreground))',
        '--rfr-message-row-quote-border': 'hsl(var(--primary))',
        '--rfr-message-row-quote-border-width': '4px',
        '--rfr-message-row-toolbar-bg': 'hsl(var(--primary))',
        '--rfr-message-row-toolbar-border': 'transparent',
        '--rfr-message-row-toolbar-radius': '999px',
        '--rfr-message-row-destructive-fg': 'hsl(var(--primary-foreground))',
        '--rfr-icon-button-radius': '999px',
        '--rfr-button-ghost-fg': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <MessageRow
        authorName="Ben Ortiz"
        avatar={<Person initials="BO" />}
        avatarSize={32}
        timestamp="12:10"
        quote="The release branch is cut."
        body="Smoke tests passed on staging."
        editedLabel="(edited)"
        actions={buildActions(nothing)}
        maxInlineActions={5}
      />
    </div>
  ),
}
