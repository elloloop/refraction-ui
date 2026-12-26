import { ReactionTray } from '@refraction-ui/react-reaction-tray'

/** What the components page shows for ReactionTray. */
export default function Preview() {
  return (
    <ReactionTray
      inlineCount={4}
      options={[
        { id: 'thumbs-up', glyph: '👍', label: 'Thumbs up' },
        { id: 'heart', glyph: '❤️', label: 'Heart', isActive: true },
        { id: 'joy', glyph: '😂', label: 'Tears of joy' },
        { id: 'party', glyph: '🎉', label: 'Party' },
        { id: 'rocket', glyph: '🚀', label: 'Rocket' },
      ]}
    />
  )
}
