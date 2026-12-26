import { ReactionBurst } from '@refraction-ui/react-floating-reactions'
import { CameraPicture } from '../video-tile/pictures'

/** What the components page shows for FloatingReactions: a moment of a burst over a call, held still. */
export default function Preview() {
  return (
    <div className="relative h-40 w-72 overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border">
      <div className="absolute inset-0 [&_svg]:size-full">
        <CameraPicture person="sky" />
      </div>
      <div className="absolute inset-0 [--rfr-floating-reactions-offset:0.75rem]">
        <ReactionBurst emoji="👋" lane={0} lanes={6} />
        <ReactionBurst emoji="👏" lane={4} lanes={6} />
      </div>
      <div className="absolute inset-0 [--rfr-floating-reactions-offset:3.75rem]">
        <ReactionBurst emoji="❤️" lane={1} lanes={6} />
        <ReactionBurst emoji="🎉" lane={5} lanes={6} />
      </div>
      <div className="absolute inset-0 [--rfr-floating-reactions-offset:6.75rem]">
        <ReactionBurst emoji="❤️" lane={0} lanes={6} />
        <ReactionBurst emoji="👏" lane={4} lanes={6} />
      </div>
    </div>
  )
}
