import * as React from 'react'
import { EmojiText } from '@refraction-ui/react-emoji-picker'
import type { Examples } from '../main'

const examples: Examples = {
  plain: () => <EmojiText text="We won 🎉 thank you ❤️" />,
  artwork: () => <EmojiText text="We won 🎉 thank you ❤️" emojiArtwork />,
  long: () => (
    <div style={{ width: 240 }}>
      <EmojiText text="The release is out 🚀 and every test passed ✅ so the whole team 👨‍👩‍👧‍👦 can rest this weekend 😴 well done 👍🏽" />
    </div>
  ),
  large: () => <EmojiText text="Big news 🔥🔥" style={{ fontSize: 32 }} />,
  only: () => <EmojiText text="😀😂🥳" />,
  none: () => <EmojiText text="No emoji in this line at all" />,
  rtl: () => (
    <div dir="rtl" style={{ width: 240 }}>
      <EmojiText text="שלום 👋 לכולם 🎉" />
    </div>
  ),
}
export default examples
