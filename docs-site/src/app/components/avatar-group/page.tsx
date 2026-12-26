import { AvatarGroupExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const avatarGroupProps = [
  { name: 'users', type: 'AvatarGroupUser[]', description: 'The people, in order. Each has an `id` and a `name`, and may have a `src` for the photo, a `status` (`online`, `away`, `busy`, `dnd` or `offline`) with a `statusLabel` in your own words, a `shape` (`circle` or `square`) and, in React, an `icon` in place of the initials.' },
  { name: 'max', type: 'number', description: 'How many avatars to show before the “+N”. Everyone shows without it.' },
  { name: 'size', type: "'xs' | 'sm' | 'md' | 'lg' | 'xl'", default: "'md'", description: 'From 24 to 64 pixels, as for Avatar.' },
  { name: 'onOverflowClick', type: '(trigger: HTMLButtonElement) => void', description: 'Makes the “+N” a button and runs when it is pressed, such as to open a list of everyone. In Astro, set `overflowButton` and listen for the click.' },
  { name: 'overflowLabel', type: 'string', default: "'2 more users'", description: 'What a screen reader calls the “+N”, such as in another language.' },
  { name: 'aria-label', type: 'string', description: 'Names the group for screen readers, such as “Guests”; without it they hear “5 users”. With a heading beside it, give `aria-labelledby` the id of that instead.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the group. It is `class` in Astro.' },
]

const usageCode = `import { AvatarGroup } from '@refraction-ui/react'

const guests = [
  { id: '1', name: 'Ada Lovelace', src: '/ada.jpg', status: 'online' as const },
  { id: '2', name: 'Alan Turing', src: '/alan.jpg', status: 'busy' as const },
  { id: '3', name: 'Grace Hopper' },
  { id: '4', name: 'Barbara Liskov' },
]

export function Guests({ onShowAll }: { onShowAll: () => void }) {
  return <AvatarGroup users={guests} max={3} aria-label="Guests" onOverflowClick={onShowAll} />
}`

const astroUsageCode = `---
import { AvatarGroup } from '@refraction-ui/astro'

const guests = [
  { id: '1', name: 'Ada Lovelace', src: '/ada.jpg', status: 'online' as const },
  { id: '2', name: 'Alan Turing', src: '/alan.jpg', status: 'busy' as const },
  { id: '3', name: 'Grace Hopper' },
  { id: '4', name: 'Barbara Liskov' },
]
---

<AvatarGroup users={guests} max={3} aria-label="Guests" overflowButton />

<dialog id="guests">
  <ul>{guests.map((guest) => <li>{guest.name}</li>)}</ul>
</dialog>

<script>
  const all = document.querySelector<HTMLDialogElement>('#guests')
  document
    .querySelector('[data-rfr-avatar-group-overflow]')
    ?.addEventListener('click', () => all?.showModal())
</script>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-avatar-radius: 0.625rem;
  --rfr-avatar-group-overlap: 0.25rem;
  --rfr-avatar-group-border: hsl(var(--card));
  --rfr-avatar-group-border-width: 3px;
  --rfr-avatar-group-overflow-bg: hsl(var(--foreground));
  --rfr-avatar-group-overflow-fg: hsl(var(--background));
}`

export default function AvatarGroupPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Avatar Group</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Everyone in a team, a meeting or a conversation, as overlapping avatars that end in a count of the rest.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Who is coming</h2>
        <p className="text-sm text-muted-foreground">The first few people show, and “+N” counts the rest.</p>
        <AvatarGroupExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Presence, missing photos and everyone else</h2>
        <p className="text-sm text-muted-foreground">
          A status puts a dot on the avatar and joins its name: a screen reader says &ldquo;Ada Lovelace
          (Online)&rdquo;. The initials show until the photo is there and stay when it fails, as Grace
          Hopper&apos;s does here. Press &ldquo;+2&rdquo; to see everyone;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onOverflowClick</code> makes it a button.
        </p>
        <AvatarGroupExamples section="presence" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Its avatars take Avatar&apos;s custom properties; the overlap, the gap and the “+N” are its own. The gap takes the colour of
          the page; on another surface, set it to the colour of that one. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">avatarGroupTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={avatarGroupProps} />
      </section>
    </div>
  )
}
