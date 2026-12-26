import { FloatingReactionsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const floatingReactionsProps = [
  {
    name: 'reactions',
    type: 'FloatingReaction[]',
    description:
      'The reactions on screen now. Each has an `id`, an `emoji` and an optional `lane`, counted from 0 at the left. Take one off after `REACTION_LIFETIME_MS`, or let `useFloatingReactions` do it.',
  },
  {
    name: 'lanes',
    type: 'number',
    default: '5',
    description: 'How many lanes the overlay is divided into, from left to right.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the overlay.',
  },
]

const hookReturn = [
  {
    name: 'reactions',
    type: 'FloatingReaction[]',
    description: 'The reactions on screen now, to hand to `FloatingReactions`.',
  },
  {
    name: 'emit',
    type: '(emoji: string, options?: { id?: string; lane?: number }) => void',
    description: 'Sends a reaction up its lane, the first one unless you say which, and removes it when it has faded. Give it the `id` that your app has for it, and one that arrives twice is shown once.',
  },
  {
    name: 'clear',
    type: '() => void',
    description: 'Removes every reaction at once.',
  },
]

const reactionBurstProps = [
  {
    name: 'emoji',
    type: 'string',
    description: 'The emoji to draw.',
  },
  {
    name: 'lane',
    type: 'number',
    default: '0',
    description: 'The lane it stands in, counted from 0 at the left.',
  },
  {
    name: 'lanes',
    type: 'number',
    default: '5',
    description: 'How many lanes its parent is divided into.',
  },
]

const usageCode = `import { Button, FloatingReactions, useFloatingReactions } from '@refraction-ui/react'

export function Call() {
  const { reactions, emit } = useFloatingReactions()

  return (
    <div className="relative h-64 overflow-hidden rounded-xl bg-muted">
      {/* The call goes here. The overlay covers its parent and lets clicks through. */}
      <FloatingReactions reactions={reactions} />
      <Button className="absolute end-4 top-4" onClick={() => emit('👋', { lane: 2 })}>
        Wave
      </Button>
    </div>
  )
}`

const astroCode = `---
import { FloatingReactions } from '@refraction-ui/astro'
---

<!-- These rise once, when the page loads. To send reactions while the page is open, use the React component. -->
<div class="relative h-64 overflow-hidden rounded-xl bg-muted">
  <FloatingReactions
    reactions={[
      { id: 'wave', emoji: '👋', lane: 1 },
      { id: 'heart', emoji: '❤️', lane: 3 },
    ]}
  />
</div>`

const brandCode = `/* Set on :root, or on one overlay. */
:root {
  --rfr-floating-reactions-size: 3.5rem;
  --rfr-floating-reactions-offset: 2.5rem;
}`

export default function FloatingReactionsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Floating Reactions</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Emoji that float up over a call or a live stream and fade away. To count reactions under a message, use{' '}
          <code className="text-sm bg-muted px-1 rounded-sm">ReactionBar</code>.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Interactive</h2>
        <p className="text-sm text-muted-foreground">
          Send a few. <code className={code}>useFloatingReactions()</code> keeps the list: it adds a reaction when you call{' '}
          <code className={code}>emit</code> and removes it 3 seconds later.
        </p>
        <FloatingReactionsExamples section="interactive" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Static burst</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>ReactionBurst</code> draws one reaction and holds it still, for a preview or a picture of
          the moment. Reactions in a <code className={code}>FloatingReactions</code> overlay always float away.
        </p>
        <FloatingReactionsExamples section="static" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Lanes</h2>
        <p className="text-sm text-muted-foreground">
          Reactions sent at the same time each take a lane, so they rise side by side instead of on top of each other. Lane
          0 is at the left; <code className={code}>lanes</code> says how many there are.
        </p>
        <FloatingReactionsExamples section="lanes" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Motion</h2>
        <p className="text-sm text-muted-foreground">
          A reaction rises over most of the overlay’s height and fades in{' '}
          <code className={code}>REACTION_LIFETIME_MS</code>, 3 seconds. The overlay brings its own keyframes, so there is
          no global CSS to add.
        </p>
        <p className="text-sm text-muted-foreground">
          When the system asks for reduced motion, a reaction stays where it appeared and only fades.
        </p>
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          How large an emoji is and how far from the edge it appears are custom properties.{' '}
          <code className={code}>floatingReactionsTokens</code> lists them.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={floatingReactionsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">useFloatingReactions() return</h2>
        <PropsTable props={hookReturn} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">ReactionBurst props</h2>
        <PropsTable props={reactionBurstProps} />
      </section>
    </div>
  )
}
