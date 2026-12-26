'use client'

import * as React from 'react'
import { ListItem, ListItemGroup, ListItemAction } from '@refraction-ui/react-list-item'
import { Badge } from '@refraction-ui/react-badge'
import { cast, Face, Glyph, type CastMember } from '../cast'

type Section = 'conversations' | 'links' | 'picker' | 'multiselect' | 'density' | 'truncation'

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-2'

interface ListItemExamplesProps {
  section: Section
}

interface Conversation {
  id: string
  name: string
  who?: CastMember
  preview: string
  time: string
  unread: number
}

const CONVERSATIONS: Conversation[] = [
  { id: 'ada', name: cast.ada, who: 'ada', preview: 'The notes are ready to read', time: '09:41', unread: 3 },
  { id: 'grace', name: cast.grace, who: 'grace', preview: 'Found the bug, it was a moth', time: '08:15', unread: 0 },
  { id: 'design', name: 'Design team', preview: 'Alan: new icons are up', time: 'Mon', unread: 12 },
  { id: 'margaret', name: cast.margaret, who: 'margaret', preview: 'See you at the launch', time: 'Sun', unread: 0 },
]

const PEOPLE: CastMember[] = ['ada', 'grace', 'alan', 'margaret', 'katherine']

/** The picture of a person, or of a group of them. */
function Picture({ who }: { who?: CastMember }) {
  if (who) return <Face who={who} size="md" />
  return (
    <span className="flex size-10 items-center justify-center rounded-full bg-category-2-wash text-category-2-foreground">
      <Glyph name="people" className="size-5" />
    </span>
  )
}

function MarkReadIcon() {
  return (
    <svg aria-hidden="true" viewBox="0 0 24 24" className="size-5" fill="none" stroke="currentColor" strokeWidth={2}>
      <path d="M2 12l5 5L18 6M12 17l1 1 9-11" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

/** Looks like a checkbox. The row itself says that it is chosen. */
function CheckIndicator({ checked }: { checked: boolean }) {
  return (
    <span
      aria-hidden="true"
      className={
        checked
          ? 'inline-flex size-5 items-center justify-center rounded-[min(calc(var(--radius)-2px),0.25rem)] border border-primary bg-primary text-primary-foreground'
          : 'inline-flex size-5 items-center justify-center rounded-[min(calc(var(--radius)-2px),0.25rem)] border border-muted-foreground/80 bg-background'
      }
    >
      {checked && (
        <svg viewBox="0 0 24 24" className="size-4" fill="none" stroke="currentColor" strokeWidth={3}>
          <path d="M5 12l5 5L20 7" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
      )}
    </span>
  )
}

function unreadLabel(c: Conversation): string {
  return c.unread > 0 ? `${c.name}, ${c.unread} unread, ${c.time}: ${c.preview}` : `${c.name}, ${c.time}: ${c.preview}`
}

function ConversationsExample() {
  const [current, setCurrent] = React.useState('ada')
  const [conversations, setConversations] = React.useState(CONVERSATIONS)
  const markRead = (id: string) =>
    setConversations((list) => list.map((c) => (c.id === id ? { ...c, unread: 0 } : c)))
  return (
    <div className={`max-w-sm ${card}`}>
      <nav aria-label="Conversations">
        <ListItemGroup kind="navigation">
          {conversations.map((c) => (
            <ListItem
              key={c.id}
              leading={<Picture who={c.who} />}
              title={c.name}
              meta={c.time}
              subtitle={c.preview}
              trailing={c.unread > 0 ? <Badge aria-hidden="true">{c.unread}</Badge> : undefined}
              emphasized={c.unread > 0}
              selected={current === c.id}
              onTap={() => setCurrent(c.id)}
              semanticLabel={unreadLabel(c)}
              action={
                <ListItemAction
                  aria-label={`Mark ${c.name} as read`}
                  disabled={c.unread === 0}
                  onClick={() => markRead(c.id)}
                >
                  <MarkReadIcon />
                </ListItemAction>
              }
            />
          ))}
        </ListItemGroup>
      </nav>
    </div>
  )
}

const SETTINGS = [
  { title: 'Profile', subtitle: 'Your name and picture' },
  { title: 'Notifications', subtitle: 'What reaches you, and when' },
  { title: 'Billing', subtitle: 'Plans and invoices' },
]

function LinksExample() {
  return (
    <div className={`max-w-sm ${card}`}>
      <nav aria-label="Settings">
        <ListItemGroup kind="navigation">
          {SETTINGS.map(({ title, subtitle }, index) => (
            <ListItem key={title} title={title} subtitle={subtitle} href={`#${title.toLowerCase()}`} selected={index === 0} />
          ))}
        </ListItemGroup>
      </nav>
    </div>
  )
}

function PickerExample() {
  const [reviewer, setReviewer] = React.useState<CastMember>('grace')
  return (
    <div className={`max-w-sm ${card}`}>
      <p id="list-item-picker-label" className="px-3 pb-3 pt-2 text-sm font-medium text-foreground">
        Who should review this?
      </p>
      <ListItemGroup kind="choice" aria-labelledby="list-item-picker-label">
        {PEOPLE.map((who) => (
          <ListItem
            key={who}
            leading={<Picture who={who} />}
            title={cast[who]}
            subtitle={`${who}@example.com`}
            selected={reviewer === who}
            onTap={() => setReviewer(who)}
          />
        ))}
      </ListItemGroup>
    </div>
  )
}

function MultiselectExample() {
  const [invited, setInvited] = React.useState<CastMember[]>(['ada', 'alan'])
  const toggle = (who: CastMember) =>
    setInvited((all) => (all.includes(who) ? all.filter((one) => one !== who) : [...all, who]))
  return (
    <div className={`max-w-sm ${card}`}>
      <p className="flex justify-between gap-3 px-3 pb-3 pt-2 text-sm font-medium text-foreground">
        Invite people
        <span className="font-normal tabular-nums text-muted-foreground">
          {invited.length} of {PEOPLE.length}
        </span>
      </p>
      <ListItemGroup kind="choice" multiselectable aria-label="Invite people">
        {PEOPLE.map((who) => (
          <ListItem
            key={who}
            density="compact"
            leading={<Picture who={who} />}
            title={cast[who]}
            trailing={<CheckIndicator checked={invited.includes(who)} />}
            selected={invited.includes(who)}
            onTap={() => toggle(who)}
          />
        ))}
      </ListItemGroup>
    </div>
  )
}

function DensityExample() {
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      {(['comfortable', 'compact'] as const).map((density) => (
        <div key={density} className={card}>
          <p className="px-3 py-2 text-xs font-medium text-muted-foreground">
            {density === 'compact' ? 'Compact' : 'Comfortable'}
          </p>
          <ListItemGroup kind="navigation">
            {CONVERSATIONS.slice(0, 3).map((c) => (
              <ListItem
                key={c.id}
                density={density}
                leading={<Picture who={c.who} />}
                title={c.name}
                meta={c.time}
                subtitle={c.preview}
                onTap={() => {}}
              />
            ))}
          </ListItemGroup>
        </div>
      ))}
    </div>
  )
}

function TruncationExample() {
  return (
    <div className={`max-w-xs ${card}`}>
      <ListItemGroup kind="navigation">
        <ListItem
          leading={<Picture />}
          title="Platform, infrastructure and developer experience"
          meta="Yesterday"
          subtitle="Katherine: the plan is in the document, please comment before Friday"
          trailing={<Badge aria-hidden="true">99+</Badge>}
          emphasized
          onTap={() => {}}
          semanticLabel="Platform, infrastructure and developer experience, more than 99 unread"
        />
      </ListItemGroup>
    </div>
  )
}

export function ListItemExamples({ section }: ListItemExamplesProps) {
  switch (section) {
    case 'conversations':
      return <ConversationsExample />
    case 'links':
      return <LinksExample />
    case 'picker':
      return <PickerExample />
    case 'multiselect':
      return <MultiselectExample />
    case 'density':
      return <DensityExample />
    case 'truncation':
      return <TruncationExample />
    default:
      return null
  }
}
