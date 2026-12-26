import { ListItemExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const listItemProps = [
  { name: 'title', type: 'React.ReactNode', description: 'The first line, such as a name. It stays on one line.' },
  { name: 'subtitle', type: 'React.ReactNode', description: 'The second line, such as the last message. It stays on one line too.' },
  { name: 'meta', type: 'React.ReactNode', description: 'At the end of the first line, such as a time. Never cut short.' },
  { name: 'leading', type: 'React.ReactNode', description: 'In front of the text: an avatar or an icon.' },
  { name: 'trailing', type: 'React.ReactNode', description: 'Behind the text: a count or a check mark. Nothing to press.' },
  {
    name: 'action',
    type: 'React.ReactNode',
    description: 'A button of its own at the end of the row, such as `ListItemAction`. Not for a `choice`.',
  },
  { name: 'selected', type: 'boolean', default: 'false', description: 'The row that is open, or an option that is chosen.' },
  { name: 'emphasized', type: 'boolean', default: 'false', description: 'Makes the row stand out, for example while it is unread.' },
  {
    name: 'onTap',
    type: '() => void',
    description: 'Called on a click, Enter or Space. In `navigation` a row with neither this nor `href` is only text.',
  },
  {
    name: 'href',
    type: 'string',
    description: 'Where the row leads. It is then a link, which opens in a new tab like any other. Not for a `choice`.',
  },
  { name: 'target / rel', type: 'string', description: 'The same as on an `<a>`, for a row with `href`.' },
  {
    name: 'renderLink',
    type: '(props) => React.ReactElement',
    description: 'Draws the link in place of `<a>`, such as the one of a router. It gets all the props of the link.',
  },
  { name: 'semanticLabel', type: 'string', description: 'What a screen reader says instead of the text of the row.' },
  {
    name: 'density',
    type: "'comfortable' | 'compact'",
    default: "'comfortable'",
    description: 'Room above and below. A row is never less than 44 pixels high.',
  },
  {
    name: 'kind',
    type: "'navigation' | 'choice'",
    default: 'from the group',
    description: 'For a row that is not in a `ListItemGroup`. Its old name is `context`, where a `choice` was a `listbox`.',
  },
  { name: 'className', type: 'string', description: 'Classes for the `<li>`, which takes its other attributes too.' },
]

const groupProps = [
  {
    name: 'kind',
    type: "'navigation' | 'choice'",
    default: "'navigation'",
    description:
      'Always say it: `navigation` for rows that open something, `choice` for options to choose from. Its old name is `context`, where a `choice` was a `listbox`.',
  },
  { name: 'multiselectable', type: 'boolean', default: 'false', description: 'Tells screen readers that more than one option may be chosen.' },
  { name: 'aria-label', type: 'string', description: 'Name of the list. One of choices needs one, here or by `aria-labelledby`.' },
  { name: 'className', type: 'string', description: 'Classes for the `<ul>`.' },
]

const actionProps = [
  { name: 'aria-label', type: 'string', description: 'Required, as the button shows only an icon.' },
  { name: 'className', type: 'string', description: 'Classes for the `<button>`, which takes its other attributes too.' },
]

const navigationCode = `import { useState } from 'react'
import { Avatar, AvatarFallback, Badge, ListItem, ListItemGroup } from '@refraction-ui/react'

const conversations = [
  { id: 'ada', name: 'Ada Lovelace', initials: 'AL', text: 'The notes are ready to read', time: '09:41', unread: 3 },
  { id: 'grace', name: 'Grace Hopper', initials: 'GH', text: 'Found the bug, it was a moth', time: '08:15', unread: 0 },
]

export function Conversations() {
  const [open, setOpen] = useState('ada')

  return (
    <nav aria-label="Conversations">
      <ListItemGroup kind="navigation">
        {conversations.map(({ id, name, initials, text, time, unread }) => (
          <ListItem
            key={id}
            leading={<Avatar size="md"><AvatarFallback>{initials}</AvatarFallback></Avatar>}
            title={name}
            subtitle={text}
            meta={time}
            trailing={unread > 0 ? <Badge>{unread}</Badge> : undefined}
            emphasized={unread > 0}
            selected={open === id}
            onTap={() => setOpen(id)}
          />
        ))}
      </ListItemGroup>
    </nav>
  )
}`

const linkCode = `<ListItemGroup kind="navigation">
  <ListItem title="Profile" subtitle="Your name and picture" href="/settings/profile" selected />
  <ListItem
    title="Billing"
    subtitle="Plans and invoices"
    href="/settings/billing"
    renderLink={(props) => <Link {...props} />}
  />
</ListItemGroup>`

const listboxCode = `<ListItemGroup kind="choice" aria-label="Who should review this?">
  {people.map(({ id, name, email }) => (
    <ListItem
      key={id}
      title={name}
      subtitle={email}
      selected={reviewer === id}
      onTap={() => setReviewer(id)}
    />
  ))}
</ListItemGroup>`

const brandCode = `/* Once for the whole app, or on any element around some rows. */
:root {
  --rfr-list-item-radius: 1.25rem;
  --rfr-list-item-height: 4rem;
  --rfr-list-item-bg-selected: hsl(var(--primary));
  --rfr-list-item-fg-selected: hsl(var(--primary-foreground));
  --rfr-list-item-subtitle-fg-selected: hsl(var(--primary-foreground));
  --rfr-list-item-meta-fg-selected: hsl(var(--primary-foreground));
  --rfr-list-item-bar-width: 0px;
}`

export default function ListItemPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">List Item</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One row of a list: a conversation, a person, a search result. It holds a picture, two lines of text, a time, a
          count, and a button of its own at the end if you need one.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Conversations</h2>
        <p className="text-sm text-muted-foreground">
          Unread rows stand out, and the open one is marked. The button at the end marks a conversation as read without
          opening it.
        </p>
        <ListItemExamples section="conversations" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: navigationCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Links</h2>
        <p className="text-sm text-muted-foreground">
          A row with <code className={code}>href</code> is a link: it can be opened in a new tab, and its address can be
          copied. Give <code className={code}>renderLink</code> the link of your router.
        </p>
        <ListItemExamples section="links" />
        <CodeBlock code={linkCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Choosing one</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>kind=&quot;choice&quot;</code> the rows are options. Tab reaches the list once, the arrow keys, Home
          and End move through it, and Enter or Space chooses.
        </p>
        <ListItemExamples section="picker" />
        <CodeBlock code={listboxCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Choosing several</h2>
        <p className="text-sm text-muted-foreground">
          Add <code className={code}>multiselectable</code> to the group and draw a check mark in <code className={code}>trailing</code>.
        </p>
        <ListItemExamples section="multiselect" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Density</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>compact</code> takes away room above and below, for long lists.
        </p>
        <ListItemExamples section="density" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Long text</h2>
        <p className="text-sm text-muted-foreground">
          Names and messages are cut short. The time and the count always stay whole.
        </p>
        <ListItemExamples section="truncation" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            In <code className={code}>navigation</code> each row is a button, or a link with{' '}
            <code className={code}>href</code>, and the open one is the current one. Put the group in a <code className={code}>&lt;nav&gt;</code> with a name.
          </li>
          <li>
            As a <code className={code}>choice</code> each row is an option, chosen or not. An option can hold no button
            and no link, so <code className={code}>action</code> and <code className={code}>href</code> are not drawn
            there.
          </li>
          <li>
            Unread rows are bold and the chosen one has a bar in front, so neither rests on color alone. Say the number of
            unread messages in <code className={code}>semanticLabel</code>.
          </li>
          <li>Rows and the button at the end are at least 44 pixels high.</li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors, corners, sizes, type and bar of a row are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>listItemTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ListItem props</h2>
        <PropsTable props={listItemProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ListItemGroup props</h2>
        <PropsTable props={groupProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ListItemAction props</h2>
        <PropsTable props={actionProps} />
      </section>
    </div>
  )
}
