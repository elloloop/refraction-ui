import { ReactionBurst } from '@refraction-ui/react-floating-reactions'
import { FloatingReactionsExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Calls & Media/FloatingReactions' }
export default meta

export const StaticBurst = { render: () => <FloatingReactionsExamples section="static" /> }
export const Lanes = { render: () => <FloatingReactionsExamples section="lanes" /> }
export const Interactive = { render: () => <FloatingReactionsExamples section="interactive" /> }

const EMOJIS = ['👋', '🎉', '❤️', '😂', '👏']

function Stage({ className = '', emojis = EMOJIS }: { className?: string; emojis?: string[] }) {
  return (
    <div className={`relative h-40 overflow-hidden rounded-lg ${className}`}>
      {emojis.map((emoji, lane) => (
        <ReactionBurst key={emoji} emoji={emoji} lane={lane} lanes={emojis.length} />
      ))}
    </div>
  )
}

/** Where reactions appear, on a light and a dark stage, in a narrow one, and one alone. */
export const Everything = {
  render: () => (
    <div className="flex flex-wrap gap-6">
      <Stage className="w-96 bg-muted" />
      <Stage className="w-96 bg-foreground" />
      <Stage className="w-44 bg-muted" />
      <Stage className="w-44 bg-muted" emojis={['🎉']} />
    </div>
  ),
}

/** Another product's look, made with custom properties alone. */
export const Branded = {
  render: () => (
    <div className="[--rfr-floating-reactions-offset:2.5rem] [--rfr-floating-reactions-size:3.5rem]">
      <Stage className="w-full max-w-lg bg-muted" />
    </div>
  ),
}
