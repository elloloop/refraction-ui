import * as React from 'react'
import { EmojiPicker, type EmojiEntry } from '@refraction-ui/react-emoji-picker'
import type { Examples } from '../main'

const recent: EmojiEntry[] = [
  { emoji: '🎉', name: 'party popper', category: 'activities', keywords: [], shortcode: 'tada' },
  { emoji: '👍', name: 'thumbs up', category: 'people', keywords: [], shortcode: '+1' },
  { emoji: '🔥', name: 'fire', category: 'travel', keywords: [], shortcode: 'fire' },
]
const nothing = () => {}

const examples: Examples = {
  plain: () => <EmojiPicker onSelect={nothing} />,
  stickers: () => <EmojiPicker onSelect={nothing} onStickerSelect={nothing} />,
  recent: () => <EmojiPicker onSelect={nothing} recentEmojis={recent} />,
  search: () => <EmojiPicker onSelect={nothing} search="heart" />,
  none: () => <EmojiPicker onSelect={nothing} search="qqqqzzzz" />,
  rtl: () => (
    <div dir="rtl">
      <EmojiPicker onSelect={nothing} />
    </div>
  ),
}
export default examples
