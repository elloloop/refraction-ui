import type * as React from 'react'
import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import { Badge } from '@refraction-ui/react-badge'
import { ListItem, ListItemAction, ListItemGroup } from '@refraction-ui/react-list-item'
import { ListItemExamples } from './examples'

const meta = { title: 'Data Display/ListItem' }
export default meta

export const Conversations = { render: () => <ListItemExamples section="conversations" /> }
export const Links = { render: () => <ListItemExamples section="links" /> }
export const Picker = { render: () => <ListItemExamples section="picker" /> }
export const Multiselect = { render: () => <ListItemExamples section="multiselect" /> }
export const Density = { render: () => <ListItemExamples section="density" /> }
export const Truncation = { render: () => <ListItemExamples section="truncation" /> }

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-2'
const long = 'A line that somebody typed without a thought for the width of the column it is shown in'
const nothing = () => {}

const avatar = (
  <Avatar>
    <AvatarFallback>AB</AvatarFallback>
  </Avatar>
)

const more = (label: string, disabled = false) => (
  <ListItemAction aria-label={label} disabled={disabled}>
    <svg aria-hidden="true" viewBox="0 0 24 24" className="size-5" fill="currentColor">
      <circle cx="5" cy="12" r="1.75" />
      <circle cx="12" cy="12" r="1.75" />
      <circle cx="19" cy="12" r="1.75" />
    </svg>
  </ListItemAction>
)

/** Both densities: each slot, selected and unread rows, a row that does nothing, and long text. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-4 md:grid-cols-2">
      {(['comfortable', 'compact'] as const).map((density) => (
        <div key={density} className={card}>
          <ListItemGroup kind="navigation" aria-label={`Rows, ${density}`}>
            <ListItem density={density} title="Only a title" onTap={nothing} />
            <ListItem density={density} title="With a second line" subtitle="And what it says" onTap={nothing} />
            <ListItem
              density={density}
              leading={avatar}
              title="With all of it"
              subtitle="And what it says"
              meta="09:41"
              trailing="3"
              action={more('More, with all of it')}
              onTap={nothing}
            />
            <ListItem
              density={density}
              leading={avatar}
              title="Selected"
              subtitle="And what it says"
              meta="09:41"
              trailing="3"
              action={more('More, selected')}
              selected
              onTap={nothing}
            />
            <ListItem
              density={density}
              leading={avatar}
              title="Not read yet"
              subtitle="And what it says"
              meta="Mon"
              trailing={<Badge>12</Badge>}
              action={more('More, not read yet')}
              emphasized
              onTap={nothing}
            />
            <ListItem
              density={density}
              leading={avatar}
              title="Selected, not read yet"
              subtitle="And what it says"
              meta="Mon"
              trailing={<Badge>12</Badge>}
              action={more('More, selected, not read yet', true)}
              emphasized
              selected
              onTap={nothing}
            />
            <ListItem
              density={density}
              leading={avatar}
              title={long}
              subtitle={long}
              meta="Yesterday"
              trailing="99+"
              onTap={nothing}
            />
            <ListItem density={density} title="Only text, not a button" meta="Sun" />
          </ListItemGroup>
        </div>
      ))}
      <ListItemGroup kind="choice" aria-label="Without a card">
        <ListItem title="An option without a card" onTap={nothing} />
        <ListItem title="The chosen option" selected onTap={nothing} />
      </ListItemGroup>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className={`max-w-sm ${card}`}
      style={{
        '--rfr-list-item-group-gap': '0.5rem',
        '--rfr-list-item-radius': '1.25rem',
        '--rfr-list-item-padding-x': '1.25rem',
        '--rfr-list-item-height': '4rem',
        '--rfr-list-item-bg': 'hsl(var(--muted))',
        '--rfr-list-item-bg-selected': 'hsl(var(--primary))',
        '--rfr-list-item-fg-selected': 'hsl(var(--primary-foreground))',
        '--rfr-list-item-subtitle-fg': 'hsl(var(--foreground)/0.8)',
        '--rfr-list-item-subtitle-fg-selected': 'hsl(var(--primary-foreground))',
        '--rfr-list-item-meta-fg': 'hsl(var(--foreground)/0.8)',
        '--rfr-list-item-meta-fg-selected': 'hsl(var(--primary-foreground))',
        '--rfr-list-item-bar-width': '0px',
        '--rfr-list-item-font-weight': '600',
      } as React.CSSProperties}
    >
      <ListItemGroup kind="navigation" aria-label="Rooms">
        <ListItem title="General" subtitle="The notes are ready" meta="09:41" selected onTap={nothing} />
        <ListItem title="Design" subtitle="New icons to look at" meta="Mon" onTap={nothing} />
        <ListItem title="Support" subtitle="All quiet" meta="Sun" onTap={nothing} />
      </ListItemGroup>
    </div>
  ),
}
