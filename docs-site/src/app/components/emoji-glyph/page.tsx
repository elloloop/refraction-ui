import { EmojiGlyphExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const emojiGlyphProps = [
  {
    name: 'emoji',
    type: 'string',
    description: 'The one emoji to draw, such as 👍. Anything else is drawn as text.',
  },
  {
    name: 'size',
    type: 'number | string',
    default: "'1em'",
    description:
      'A number is in pixels, and grows with the font size of the reader. A string is any CSS length.',
  },
  {
    name: 'animate',
    type: 'boolean',
    default: 'true',
    description:
      'Plays the animation of an emoji that has one. With `false` it is always the still picture, as it is for people who ask for less motion.',
  },
  {
    name: 'animatedBaseUrl',
    type: 'string',
    default: 'jsDelivr, a fixed version',
    description: 'The folder that holds the animations. Set it to serve them yourself.',
  },
  {
    name: 'twemojiBaseUrl',
    type: 'string',
    default: 'jsDelivr, a fixed version',
    description: 'The folder that holds the still pictures.',
  },
  {
    name: 'loadAnimation',
    type: '(request: { url, container, signal }) => Promise<{ destroy(): void }>',
    default: 'lottieEmojiGlyphLoader',
    description:
      'Starts the animation when the emoji first comes into view. Pass your own to use another player, or none in a test.',
  },
  {
    name: 'onAnimationError',
    type: '(error: unknown) => void',
    description: 'An animation could not be loaded. The still picture stays.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'More classes for the glyph. Any other attribute of a `span` is passed on too.',
  },
]

const usageCode = `import { Button, EmojiGlyph } from '@refraction-ui/react'

export function ThumbsUp({ count }: { count: number }) {
  return (
    <Button variant="outline" aria-label={\`Thumbs up, \${count} reactions\`}>
      <EmojiGlyph emoji="👍" size={20} />
      {count}
    </Button>
  )
}`

const selfHostCode = `<EmojiGlyph emoji="🔥" animatedBaseUrl="/emoji-animated" twemojiBaseUrl="/emoji" />`

const keyCode = `import { emojiGlyphKey, resolveEmojiGlyphSources } from '@refraction-ui/react'

// The file name of its animation, without ".json"
emojiGlyphKey('👍🏽')
// '1f44d_1f3fd'

// What it can be drawn with, the best first
resolveEmojiGlyphSources('👍').map(({ kind }) => kind)
// ['animated', 'twemoji', 'native']`

const brandCode = `/* On :root for every emoji glyph, or on any element around one. */
:root {
  --rfr-emoji-glyph-offset: -0.1em; /* how far it hangs below the line of text */
  --rfr-emoji-glyph-native-size: 0.85em;
  --rfr-emoji-glyph-duration: 0ms; /* no fade when a picture has loaded */
}`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

const Link = ({ href, children }: { href: string; children: React.ReactNode }) => (
  <a className="text-primary underline underline-offset-4" href={href}>
    {children}
  </a>
)

export default function EmojiGlyphPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Emoji Glyph</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One emoji that looks the same on every device, the web and Flutter alike, and moves if there is an
          animation of it.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <EmojiGlyphExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock code={usageCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In reactions</h2>
        <p className="text-sm text-muted-foreground">
          A screen reader skips the glyph, so the button around it says which reaction it is and how many
          there are. One that is yours is filled, and has <Code>aria-pressed</Code>.
        </p>
        <EmojiGlyphExamples section="reactions" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">What it is drawn with</h2>
        <p className="text-sm text-muted-foreground">
          The animation, if there is one of the emoji. If not, a still picture; and if there is none of that
          either, the glyph of the system. That one is there from the start, and the others fade in over it,
          so a slow connection never leaves an empty box.
        </p>
        <EmojiGlyphExamples section="fallback" />
        <CodeBlock code={keyCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Without motion</h2>
        <p className="text-sm text-muted-foreground">
          <Code>animate={'{false}'}</Code> never loads the animation. Nor does a device that is set to
          reduce motion, and an emoji that is moving when the setting changes stops at once.
        </p>
        <EmojiGlyphExamples section="still" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">From your own server</h2>
        <p className="text-sm text-muted-foreground">
          The pictures come from jsDelivr. An emoji that moves loads its animation, most of them under
          100 kB, shortly before it comes into view; the player, about 47 kB, is loaded once per page. To
          serve both yourself, copy the folders <Code>emoji_animated</Code> and <Code>twemoji</Code> from{' '}
          <Code>packages/flutter/assets</Code> in the repository and say where they are.
        </p>
        <EmojiGlyphExamples section="self-hosted" />
        <CodeBlock code={selfHostCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          A brand sets any of these custom properties, for the whole app or on one element;{' '}
          <Code>emojiGlyphTokens</Code> lists them all. The size is the <Code>size</Code> prop, or that of
          the text around it.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          The glyph is always <Code>aria-hidden</Code>. Where it means something, say so in the label of the
          button around it, or in text that only a screen reader reads.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Licenses</h2>
        <p className="text-sm text-muted-foreground">
          Both sets of pictures are under{' '}
          <Link href="https://creativecommons.org/licenses/by/4.0/">CC BY 4.0</Link>, which asks you to name
          their makers, for example on the About page of your app:
        </p>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The animations:{' '}
            <Link href="https://googlefonts.github.io/noto-emoji-animation/">Noto animated emoji</Link>,
            © Google Inc. and contributors.
          </li>
          <li>
            The still pictures: <Link href="https://github.com/jdecked/twemoji">Twemoji</Link>, © Twitter,
            Inc. and contributors.
          </li>
          <li>
            The player, <Link href="https://github.com/airbnb/lottie-web">lottie-web</Link>, is under the MIT
            license.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={emojiGlyphProps} />
      </section>
    </div>
  )
}
