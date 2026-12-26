import { ReactionBarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const reactionProps = [
  { name: 'reactions', type: 'Reaction[]', description: 'The reactions in order, each with its `emoji`, its `count` and `userReacted`, whether you are among them. A `label` gives it a name for a screen reader, and `reactors` says who reacted, on hover and focus.' },
  { name: 'onToggle', type: '(emoji: string) => void', description: 'Called when a reaction is pressed. Without it the reactions are shown and cannot be pressed. In Astro the bar counts by itself and sends `rfr-reaction-toggle`; `interactive={false}` only shows it there.' },
  { name: 'onAddReaction', type: '(trigger: HTMLButtonElement) => void', description: 'Called when the add button is pressed, with that button, so that a picker can open beside it. Without it there is no add button. In Astro it is the event `rfr-reaction-add`.' },
  { name: 'showAddButton', type: 'boolean', default: 'true', description: 'Set it to `false` for no add button.' },
  { name: 'maxVisible', type: 'number', description: 'How many reactions show before a button such as `+2`, which opens the rest.' },
  { name: 'showCounts', type: 'boolean', default: 'true', description: 'Set it to `false` for the emoji alone. A count of 0 is never written.' },
  { name: 'renderGlyph', type: '(reaction: Reaction) => ReactNode', description: 'Draws a reaction, for artwork of your own in place of the emoji. React only.' },
  { name: 'strings', type: 'Partial<ReactionBarStrings>', description: 'Your own words, or another language: the names of the group, of each reaction and of the buttons, and the sentence that says who reacted.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const usageCode = `import { useState } from 'react'
import { ReactionBar, type Reaction } from '@refraction-ui/react'

export function MessageReactions({ initial }: { initial: Reaction[] }) {
  const [reactions, setReactions] = useState(initial)

  function toggle(emoji: string) {
    setReactions((all) =>
      all
        .map((one) => {
          if (one.emoji !== emoji) return one
          const count = one.count + (one.userReacted ? -1 : 1)
          return { ...one, count, userReacted: !one.userReacted }
        })
        .filter((one) => one.count > 0),
    )
  }

  return <ReactionBar reactions={reactions} onToggle={toggle} />
}`

const astroUsageCode = `---
import { ReactionBar } from '@refraction-ui/astro'

const { reactions } = Astro.props
---

<ReactionBar id="message-reactions" reactions={reactions} showAddButton={false} />

<script>
  const bar = document.getElementById('message-reactions')
  bar?.addEventListener('rfr-reaction-toggle', (event) => {
    // { emoji, userReacted, count }
    const body = JSON.stringify((event as CustomEvent).detail)
    fetch('/api/reactions', { method: 'POST', body })
  })
</script>`

const workCode = `<ReactionBar
  reactions={[
    { emoji: '👀', label: 'Looking', count: 2, userReacted: false, reactors: ['Ana', 'Sam'] },
    { emoji: '🎉', label: 'Celebrate', count: 1, userReacted: false, reactors: ['Kim'] },
  ]}
  maxVisible={3}
  onToggle={toggle}
  onAddReaction={(button) => openPicker(button)}
/>`

const brandCode = `/* Set on :root, or on one bar. */
:root {
  --rfr-reaction-bar-height: 2.25rem;
  --rfr-reaction-bar-padding-x: 0.75rem;
  --rfr-reaction-bar-radius: 0.75rem;
  --rfr-reaction-bar-emoji-size: 1.125rem;
  --rfr-reaction-bar-bg: hsl(var(--muted));
  --rfr-reaction-bar-border: transparent;
  --rfr-reaction-bar-bg-active: hsl(var(--foreground));
  --rfr-reaction-bar-fg-active: hsl(var(--background));

  /* Who reacted: the look of every tooltip. */
  --rfr-tooltip-radius: 0.75rem;
}`

export default function ReactionBarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Reaction Bar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The emoji people left on a message, with how many of each. Press one to add yours or take it back.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          A reaction of yours stands out. Press it again to take it back.
        </p>
        <ReactionBarExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Who reacted, and adding one</h2>
        <p className="text-sm text-muted-foreground">
          Hover a reaction, or go to it with Tab, to see who left it. After three, a button opens the rest. The add
          button is handed to your picker, here an{' '}
          <code className="text-xs bg-muted px-1 rounded">EmojiPicker</code>, so that it can open beside it.
        </p>
        <ReactionBarExamples section="work-chat" />
        <CodeBlock code={workCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, sizes and corners are custom properties. What you leave out follows the theme.{' '}
          <code className="text-xs bg-muted px-1 rounded">reactionBarTokens</code> lists its own, and{' '}
          <code className="text-xs bg-muted px-1 rounded">tooltipTokens</code> those of every tooltip.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={reactionProps} />
      </section>
    </div>
  )
}
