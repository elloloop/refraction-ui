import { LiveCaptions } from '@refraction-ui/react-live-captions'
import { Scenery } from '../scenery'

/** What the components page shows for Live Captions: the words over a film. */
export default function Preview() {
  return (
    <div className="relative h-44 w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border">
      <Scenery wide scene="night" className="absolute inset-0 size-full" />
      <div className="absolute inset-x-3 bottom-3 @md:inset-x-20">
        <LiveCaptions
          cues={[
            { id: '1', speaker: 'Mina', text: 'Is that the lighthouse?', final: true },
            { id: '2', speaker: 'Theo', text: 'No, that is the moon', final: false },
          ]}
        />
      </div>
    </div>
  )
}
