import { ReactionBar } from '@refraction-ui/react-reaction-bar'

/** What the components page shows for ReactionBar. */
export default function Preview() {
  return (
    <ReactionBar
      reactions={[
        { emoji: '👍', count: 5, userReacted: true },
        { emoji: '❤️', count: 3, userReacted: false },
        { emoji: '🎉', count: 1, userReacted: false },
      ]}
      onToggle={() => {}}
      onAddReaction={() => {}}
    />
  )
}
