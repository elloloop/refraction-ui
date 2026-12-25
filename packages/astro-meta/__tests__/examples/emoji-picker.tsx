import { EMOJI_DATA, EmojiPicker, EmojiText, nativeEmojiRenderer } from '@refraction-ui/react-emoji-picker'
import type { Pair } from '../to-astro'

const recentEmojis = EMOJI_DATA.activities.slice(0, 6)

/** A page of HTML holds no function, so in Astro the glyphs of the system are the default. */
const picker: Pair = {
  react: <EmojiPicker className="h-50 w-64" emojiRenderer={nativeEmojiRenderer} recentEmojis={recentEmojis} />,
  astro: <EmojiPicker className="h-50 w-64" recentEmojis={recentEmojis} />,
}
export default picker

export const withoutStickers: Pair = {
  react: <EmojiPicker emojiRenderer={nativeEmojiRenderer} stickerSets={[]} />,
  astro: <EmojiPicker stickerSets={[]} />,
}
export const text = <EmojiText text="Done 🎉" />
/** The artwork is drawn by the core package for Astro and by React itself there. */
export const textWithArtwork: Pair = {
  react: null,
  astro: <EmojiText text="Done 🎉" emojiArtwork twemojiBaseUrl="/emoji" />,
}
