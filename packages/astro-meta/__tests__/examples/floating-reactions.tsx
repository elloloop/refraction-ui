import { FloatingReactions } from '@refraction-ui/react-floating-reactions'

export const overlay = (
  <FloatingReactions
    lanes={3}
    reactions={[
      { id: 'wave', emoji: '👋', lane: 0 },
      { id: 'clap', emoji: '👏', lane: 2 },
    ]}
  />
)
