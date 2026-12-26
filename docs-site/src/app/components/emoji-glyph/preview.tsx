import { EmojiGlyph } from '@refraction-ui/react-emoji-glyph'
import { siteFolder } from '../site-files'

/**
 * What the components page shows for EmojiGlyph. The pictures are the
 * site's own, so that the preview needs nothing from another one.
 */
export default function Preview() {
  return (
    <div className="flex items-center gap-4">
      {['❤️', '🔥', '👩‍💻', '🇯🇵'].map((emoji) => (
        <EmojiGlyph key={emoji} emoji={emoji} size={40} animate={false} twemojiBaseUrl={siteFolder('emoji')} />
      ))}
    </div>
  )
}
