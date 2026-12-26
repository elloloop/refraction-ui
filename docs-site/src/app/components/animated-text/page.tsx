import { AnimatedTextExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const animatedTextProps = [
  { name: 'words', type: 'string[]', description: 'The words, shown one after the other.' },
  { name: 'interval', type: 'number', default: '2500', description: 'Milliseconds from one word to the next.' },
  { name: 'transitionDuration', type: 'number', default: '1000', description: 'Milliseconds a change takes: half for the old word to fade out, half for the new one to fade in.' },
  { name: 'text', type: 'string', description: 'In place of `words`: one text that comes in once. Another text starts over.' },
  { name: 'type', type: "'fade' | 'slide-up'", default: "'fade'", description: 'How the `text` comes in: it fades in, or slides up while it does.' },
  { name: 'duration', type: 'number', default: '500', description: 'Milliseconds the `text` takes to come in.' },
  { name: 'onFinished', type: '() => void', description: 'Runs when all of the `text` is there. In Astro, listen for `rfr-animated-text-finish`.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const typewriterProps = [
  { name: 'text', type: 'string', description: 'The text to type out. Another text starts over.' },
  { name: 'speed', type: 'number', default: '50', description: 'Milliseconds from one letter to the next.' },
  { name: 'startDelay', type: 'number', default: '0', description: 'Milliseconds before the first letter.' },
  { name: 'onFinished', type: '() => void', description: 'Runs when the last letter is there. In Astro, listen for `rfr-animated-text-finish`.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const usageCode = `import { AnimatedText, TypewriterText } from '@refraction-ui/react'

export function Welcome() {
  return (
    <>
      <h1>
        Interfaces that are <AnimatedText words={['calm.', 'accessible.', 'fast.']} />
      </h1>
      <p>
        <TypewriterText text="Three people replied overnight." startDelay={400} />
      </p>
      <p>
        <AnimatedText text="Here is what they said." type="slide-up" />
      </p>
    </>
  )
}`

const astroUsageCode = `---
import { AnimatedText, TypewriterText } from '@refraction-ui/astro'
---

<h1>
  Interfaces that are <AnimatedText words={['calm.', 'accessible.', 'fast.']} />
</h1>
<p>
  <TypewriterText text="Three people replied overnight." startDelay={400} />
</p>
<p>
  <AnimatedText text="Here is what they said." type="slide-up" />
</p>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-animated-text-fg: hsl(var(--primary-text));
  --rfr-animated-text-cursor-fg: hsl(var(--primary));
  --rfr-animated-text-cursor-width: 0.5em;
}`

export default function AnimatedTextPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Animated Text</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Text that moves, in three ways: a word that gives way to the next one in a list, a line that fades or slides
          in, and one typed out letter by letter.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Examples</h2>
        <p className="text-sm text-muted-foreground">
          The word carousel fades from one word to the next. A text that comes in does so once. The typewriter holds the
          room of the whole text from the start, so no line jumps while it types. Someone who asked for less motion gets
          the words without the fade, and the text all at once.
        </p>
        <AnimatedTextExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colour of the word, the cursor and the pace of a text that comes in are custom properties; size and weight
          come from the text around them.{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">animatedTextTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">AnimatedText</h3>
        <PropsTable props={animatedTextProps} />
        <h3 className="text-sm font-semibold text-foreground">TypewriterText</h3>
        <PropsTable props={typewriterProps} />
      </section>
    </div>
  )
}
