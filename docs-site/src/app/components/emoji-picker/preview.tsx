import { EMOJI_DATA, EmojiPicker, nativeEmojiRenderer } from '@refraction-ui/react-emoji-picker'

/** What the components page shows for EmojiPicker: a small one, with the glyphs of the system. It fades where it goes on. */
export default function Preview() {
  return (
    <div className="relative w-72 overflow-hidden rounded-[var(--card-radius,var(--radius))]">
      <EmojiPicker
        className="h-56 w-full"
        emojiRenderer={nativeEmojiRenderer}
        recentEmojis={EMOJI_DATA.activities.slice(0, 7)}
        stickerSets={[]}
      />
      <div aria-hidden="true" className="pointer-events-none absolute inset-x-px bottom-px h-10 rounded-b-[var(--card-radius,var(--radius))] bg-gradient-to-t from-popover to-transparent" />
    </div>
  )
}
