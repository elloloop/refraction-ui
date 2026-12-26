import { EmojiPickerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const emojiPickerProps = [
  { name: 'onSelect', type: '(emoji: EmojiEntry) => void', description: 'An emoji was picked: its `emoji`, `name`, `category`, `keywords` and `shortcode`. In Astro, listen for `rfr-emoji-select`; its `detail` has the first three.' },
  { name: 'search', type: 'string', default: "''", description: 'What it searches for to start with. In React a new value takes the place of what is typed.' },
  { name: 'recentEmojis', type: 'EmojiEntry[]', default: '[]', description: 'The ones used last, the latest first, to start with. The picker adds what is picked, and shows it at the next change of category, so that nothing moves under the pointer.' },
  { name: 'maxRecent', type: 'number', default: '24', description: 'How many of the ones used last are kept.' },
  { name: 'emojiRenderer', type: '(emoji: EmojiEntry) => ReactNode', default: 'twemojiRenderer', description: 'Draws each emoji. `nativeEmojiRenderer` leaves them to the system. React only.' },
  { name: 'emojiArtwork', type: 'boolean', default: 'false', description: 'Draws the emoji with Twemoji. Astro only; React does so unless `emojiRenderer` says otherwise.' },
  { name: 'twemojiBaseUrl', type: 'string', default: 'jsDelivr, a fixed version', description: 'The folder that holds the Twemoji pictures. Set it to serve them yourself.' },
  { name: 'category', type: 'EmojiCategory', default: "'smileys'", description: 'The category it starts on. Astro only.' },
  { name: 'stickerSets', type: 'StickerSet[]', default: '[STARTER_STICKER_SET]', description: 'What is on the sticker tab, whose emoji is the `icon` of the first set. `[]` leaves the tab out, and so does React without `onStickerSelect`.' },
  { name: 'onStickerSelect', type: '(sticker: StickerItem) => void', description: 'A sticker was picked. In Astro, listen for `rfr-sticker-select`; its `detail` has the `id` and the `label`.' },
  { name: 'stickerRenderer', type: '(sticker: StickerItem) => ReactNode', default: 'defaultStickerRenderer', description: 'Draws each sticker. A Lottie sticker needs one of your own, with a player. React only.' },
  { name: 'className', type: 'string', description: 'More classes for the picker. One that sets the width or the height wins. In Astro this is `class`.' },
]

const emojiTextProps = [
  { name: 'text', type: 'string', description: 'The text, with any emoji in it.' },
  { name: 'emojiArtwork', type: 'boolean', default: 'false', description: 'Draws the emoji with Twemoji. Left out, no picture is asked for.' },
  { name: 'twemojiBaseUrl', type: 'string', default: 'jsDelivr, a fixed version', description: 'The folder that holds the Twemoji pictures.' },
]

const usageCode = `import { useState } from 'react'
import { EmojiPicker, Textarea } from '@refraction-ui/react'

export function MessageField() {
  const [message, setMessage] = useState('')

  return (
    <>
      <Textarea
        aria-label="Message"
        value={message}
        onChange={(event) => setMessage(event.target.value)}
      />
      <EmojiPicker onSelect={({ emoji }) => setMessage((text) => text + emoji)} />
    </>
  )
}`

const astroCode = `---
import { EmojiPicker, Textarea } from '@refraction-ui/astro'
---

<Textarea id="message" aria-label="Message" />
<EmojiPicker id="emoji" emojiArtwork />

<script>
  const message = document.querySelector<HTMLTextAreaElement>('#message')

  document.querySelector('#emoji')?.addEventListener('rfr-emoji-select', (event) => {
    if (message) message.value += (event as CustomEvent).detail.emoji
  })
</script>`

const artworkCode = `import { EmojiPicker, nativeEmojiRenderer } from '@refraction-ui/react'

// The emoji of the system, and no pictures to load
<EmojiPicker emojiRenderer={nativeEmojiRenderer} />

// Twemoji, from your own server
<EmojiPicker twemojiBaseUrl="/emoji" />`

const artworkAstroCode = `---
import { EmojiPicker } from '@refraction-ui/astro'
---

<!-- The emoji of the system, and no pictures to load -->
<EmojiPicker />

<!-- Twemoji, from your own server -->
<EmojiPicker emojiArtwork twemojiBaseUrl="/emoji" />`

const textCode = `import { EmojiText } from '@refraction-ui/react'

<EmojiText emojiArtwork text="We won 🎉 thank you ❤️" />`

const textAstroCode = `---
import { EmojiText } from '@refraction-ui/astro'
---

<EmojiText emojiArtwork text="We won 🎉 thank you ❤️" />`

const stickersCode = `import { EmojiPicker, STARTER_STICKER_SET, type StickerSet } from '@refraction-ui/react'

const rowing: StickerSet = {
  id: 'rowing',
  label: 'Rowing club',
  stickers: [
    { id: 'oars', label: 'Crossed oars', kind: 'image', source: '/stickers/oars.webp' },
  ],
}

export function StickerPicker({ onSend }: { onSend: (id: string) => void }) {
  return (
    <EmojiPicker
      stickerSets={[rowing, STARTER_STICKER_SET]}
      onStickerSelect={({ id }) => onSend(id)}
    />
  )
}`

const stickersAstroCode = `---
import { EmojiPicker } from '@refraction-ui/astro'

const oars = { id: 'oars', label: 'Crossed oars', kind: 'image', source: '/stickers/oars.webp' } as const
---

<EmojiPicker
  id="stickers"
  stickerSets={[{ id: 'rowing', label: 'Rowing club', stickers: [oars] }]}
/>

<script>
  document.querySelector('#stickers')?.addEventListener('rfr-sticker-select', (event) => {
    console.log((event as CustomEvent).detail.id)
  })
</script>`

const brandCode = `/* On :root for every emoji picker, or on any element around one. */
:root {
  --rfr-emoji-picker-width: 24rem;
  --rfr-emoji-picker-height: 26rem;
  --rfr-emoji-picker-cell-size: 3rem;
  --rfr-emoji-picker-emoji-size: 2rem;
  --rfr-emoji-picker-field-radius: 999px;
  --rfr-emoji-picker-tab-filter: none; /* every tab in full color */

  /* These two are read by every menu. */
  --rfr-menu-radius: 1.5rem;
  --rfr-menu-item-bg-active: hsl(var(--primary) / 0.15);
}`

const Code = ({ children }: { children: React.ReactNode }) => (
  <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">{children}</code>
)

export default function EmojiPickerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Emoji Picker</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          All 1,906 emoji of Unicode 16, by category or by search, with the ones used last on top and
          stickers beside them.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <EmojiPickerExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The picker is only the panel. To open it from a button, put it in a popover.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Whose drawings</h2>
        <p className="text-sm text-muted-foreground">
          Every system draws emoji its own way. In React the picker shows Twemoji, so that everyone sees the
          same ones; each is a small picture, loaded as it comes into view. Pass{' '}
          <Code>nativeEmojiRenderer</Code> for those of the system, or a function of your own for any other
          set. In Astro the emoji are the system&apos;s until you set <Code>emojiArtwork</Code>.
        </p>
        <EmojiPickerExamples section="artwork" />
        <CodeBlock frameworks={{ react: artworkCode, astro: artworkAstroCode }} />
        <p className="text-sm text-muted-foreground">
          Twemoji is © Twitter and its contributors, under{' '}
          <a
            className="text-primary underline underline-offset-4"
            href="https://creativecommons.org/licenses/by/4.0/"
          >
            CC BY 4.0
          </a>
          . An app that shows it has to say so, for example on its About page.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Emoji in a text</h2>
        <p className="text-sm text-muted-foreground">
          <Code>EmojiText</Code> draws the emoji people typed the way the picker does. They stay text, to
          select and to copy. An emoji without a picture, or whose picture does not load, is drawn by the
          system.
        </p>
        <EmojiPickerExamples section="text" />
        <CodeBlock frameworks={{ react: textCode, astro: textAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Stickers</h2>
        <p className="text-sm text-muted-foreground">
          The last tab holds stickers, once <Code>onStickerSelect</Code> is told of them. A small set comes with
          the picker; add your own with <Code>stickerSets</Code>, as SVG or as pictures, or pass an empty list to
          leave the tab out, as Astro shows it always. A sticker that moves holds still for people who ask for less motion, if it is an SVG.
        </p>
        <EmojiPickerExamples section="stickers" />
        <CodeBlock frameworks={{ react: stickersCode, astro: stickersAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          A brand sets any of these custom properties, for the whole app or on one element. Each one left out
          follows the theme, and a row holds as many emoji as fit. <Code>emojiPickerTokens</Code> lists its
          own, <Code>menuTokens</Code> those every menu shares.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keyboard</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            Tab goes from the search to the tabs, to the emoji, and out of the picker. It comes back to the emoji it
            left.
          </li>
          <li>The arrow keys move between the tabs, and between the emoji or stickers by row and column.</li>
          <li>Home and End go to the ends of a row, and with Ctrl or ⌘ to the first and the last emoji.</li>
          <li>Enter and Space pick, and the focus stays, to pick another.</li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={emojiPickerProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">EmojiText</h2>
        <PropsTable props={emojiTextProps} />
      </section>
    </div>
  )
}
