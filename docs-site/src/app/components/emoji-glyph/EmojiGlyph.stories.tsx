import { EmojiGlyph } from '@refraction-ui/react-emoji-glyph'
import { EmojiGlyphExamples } from './examples'

// Curated from the docs-site examples (real component, real props).
const meta = { title: 'Chat & AI/EmojiGlyph' }
export default meta

export const Basic = { render: () => <EmojiGlyphExamples section="basic" /> }
export const FallbackOrder = {
  render: () => <EmojiGlyphExamples section="fallback" />,
}
export const Still = { render: () => <EmojiGlyphExamples section="still" /> }
export const InReactions = {
  render: () => <EmojiGlyphExamples section="reactions" />,
}
export const SelfHosted = {
  render: () => <EmojiGlyphExamples section="self-hosted" />,
}

const EMOJIS = ['👍', '❤️', '😂', '🎉', '🔥', '🇬🇧', '❤︎']

/** Every size, in a line of text, and as it looks before the art has loaded. */
export const Everything = {
  render: () => (
    <div className="flex flex-col gap-6 text-foreground">
      {[16, 24, 40, 64].map((size) => (
        <div key={size} className="flex items-center gap-4">
          {EMOJIS.map((emoji) => (
            <EmojiGlyph key={emoji} emoji={emoji} size={size} animate={false} />
          ))}
        </div>
      ))}
      <p className="text-base">
        Shipped it <EmojiGlyph emoji="🔥" animate={false} /> thanks <EmojiGlyph emoji="❤️" animate={false} /> all
      </p>
      <p className="text-base">
        Not loaded <EmojiGlyph emoji="🔥" animate={false} twemojiBaseUrl="/none" /> thanks{' '}
        <EmojiGlyph emoji="❤️" animate={false} twemojiBaseUrl="/none" /> all
      </p>
      <div className="flex items-center gap-4">
        {EMOJIS.map((emoji) => (
          <EmojiGlyph key={emoji} emoji={emoji} size={40} animate={false} twemojiBaseUrl="/none" />
        ))}
      </div>
    </div>
  ),
}

/** Another product's look, made with custom properties alone. */
export const Branded = {
  render: () => (
    <p className="text-2xl text-foreground [--rfr-emoji-glyph-native-size:0.7em] [--rfr-emoji-glyph-offset:0em]">
      On the baseline <EmojiGlyph emoji="🎉" animate={false} /> and smaller{' '}
      <EmojiGlyph emoji="❤︎" animate={false} />
    </p>
  ),
}
