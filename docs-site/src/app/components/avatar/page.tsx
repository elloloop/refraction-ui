import { AvatarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const avatarProps = [
  { name: 'size', type: "'xs' | 'sm' | 'md' | 'lg' | 'xl'", default: "'md'", description: 'From 24 to 64 pixels.' },
  { name: 'shape', type: "'circle' | 'square'", default: "'circle'", description: 'A circle for a person, a square with rounded corners for a team or a company.' },
  { name: 'aria-label', type: 'string', description: 'Names the avatar where no name stands beside it. Without it, the `alt` of the photo or the initials are read out.' },
  { name: 'presence', type: "'online' | 'away' | 'busy' | 'dnd' | 'offline'", description: 'Shows a dot at the lower corner. The status joins the `aria-label`, as in `Ada Lovelace (Away)`; without a label the dot has a name of its own.' },
  { name: 'presenceLabel', type: 'string', description: 'The status in your own words, such as in another language.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the avatar. It is `class` in Astro.' },
  { name: 'children', type: 'ReactNode', description: 'An `AvatarImage`, an `AvatarFallback`, or both.' },
]

const avatarImageProps = [
  { name: 'src', type: 'string', description: 'The photo.' },
  { name: 'alt', type: 'string', default: "''", description: 'The name of the person. Leave it empty where the name stands beside the photo or is the `aria-label` of the avatar.' },
]

const avatarFallbackProps = [
  { name: 'children', type: 'ReactNode', description: 'What shows while there is no photo: initials, or an icon, which is half as large as the avatar.' },
]

const usageCode = `import { Avatar, AvatarFallback, AvatarImage } from '@refraction-ui/react'

export function Author() {
  return (
    <Avatar size="lg" aria-label="Ada Lovelace" presence="online">
      <AvatarImage src="/ada.jpg" alt="" />
      <AvatarFallback>AL</AvatarFallback>
    </Avatar>
  )
}`

const astroUsageCode = `---
import { Avatar, AvatarFallback, AvatarImage } from '@refraction-ui/astro'
---

<Avatar size="lg" aria-label="Ada Lovelace" presence="online">
  <AvatarImage src="/ada.jpg" alt="" />
  <AvatarFallback>AL</AvatarFallback>
</Avatar>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-avatar-radius: 0.625rem;
  --rfr-avatar-size: 2.75rem;
  --rfr-avatar-bg: hsl(var(--primary));
  --rfr-avatar-fg: hsl(var(--primary-foreground));
  --rfr-avatar-font-weight: 700;
  --rfr-avatar-presence-border: hsl(var(--card));
}`

export default function AvatarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Avatar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A person or a team as a photo, or as initials until there is one.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">From 24 pixels, for a line of text, to 64, for the head of a profile.</p>
        <AvatarExamples section="sizes" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Photo and initials</h2>
        <p className="text-sm text-muted-foreground">The initials show until the photo is there, and stay when it fails.</p>
        <AvatarExamples section="fallback" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Presence</h2>
        <p className="text-sm text-muted-foreground">
          A dot says whether someone is around, and joins the name: a screen reader says &ldquo;Ada Lovelace
          (Online)&rdquo;. Busy and do not disturb share a colour, so write the status out where it matters.
        </p>
        <AvatarExamples section="presence" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, initials, corners, every size and the presence dot are custom properties. The gap around the dot takes the colour of
          the page; on another surface, set it to the colour of that one. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">avatarTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">Avatar</h3>
        <PropsTable props={avatarProps} />
        <h3 className="text-sm font-semibold text-foreground">AvatarImage</h3>
        <PropsTable props={avatarImageProps} />
        <h3 className="text-sm font-semibold text-foreground">AvatarFallback</h3>
        <PropsTable props={avatarFallbackProps} />
      </section>
    </div>
  )
}
