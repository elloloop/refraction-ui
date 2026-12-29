import * as React from 'react'
import { EmojiGlyph } from '@refraction-ui/react-emoji-glyph'
import type { Examples } from '../main'

const row = { display: 'flex', alignItems: 'center', gap: 12 }

const examples: Examples = {
  sizes: () => (
    <div>
      <div style={row}>
        <EmojiGlyph emoji="👍" size={16} />
        <EmojiGlyph emoji="🎉" size={24} />
        <EmojiGlyph emoji="❤️" size={48} />
        <EmojiGlyph emoji="🔥" size={96} />
      </div>
      <p style={{ margin: 0 }}>A caption that is wider than the row of pictures above it</p>
    </div>
  ),
  inline: () => (
    <div style={{ width: 300 }}>
      <p style={{ margin: 0 }}>
        Great work <EmojiGlyph emoji="👍" /> the release is out <EmojiGlyph emoji="🎉" />
      </p>
      <p style={{ margin: 0, fontSize: 32 }}>
        Big words <EmojiGlyph emoji="🚀" />
      </p>
    </div>
  ),
  kinds: () => (
    <div style={row}>
      <EmojiGlyph emoji="👨‍👩‍👧‍👦" size={32} />
      <EmojiGlyph emoji="🇮🇳" size={32} />
      <EmojiGlyph emoji="👍🏽" size={32} />
      <EmojiGlyph emoji="1️⃣" size={32} />
      <EmojiGlyph emoji="A" size={32} />
    </div>
  ),
  still: () => (
    <div>
      <div style={row}>
        <EmojiGlyph emoji="🔥" size={48} animate={false} />
        <EmojiGlyph emoji="🥳" size={48} animate={false} />
      </div>
      <p style={{ margin: 0 }}>A caption that is wider than the row of pictures above it</p>
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <div style={row}>
        <EmojiGlyph emoji="👉" size={32} />
        <EmojiGlyph emoji="🎉" size={32} />
      </div>
      <p style={{ margin: 0 }}>A caption that is wider than the row of pictures above it</p>
    </div>
  ),
}
export default examples
