import { VideoStage, type VideoStageParticipant } from '@refraction-ui/react-video-stage'
import { CameraPicture, type Person } from '../video-tile/pictures'

const PEOPLE: (VideoStageParticipant & { person: Person })[] = [
  { id: 'a', name: 'Noor', person: 'sky', speaking: true },
  { id: 'b', name: 'Theo', person: 'sand' },
  { id: 'c', name: 'Imani', person: 'leaf', handRaised: true },
  { id: 'd', name: 'Mina', person: 'clay', micState: 'muted' },
]

/** What the components page shows for VideoStage: the one who speaks, and the others beside them. */
export default function Preview() {
  return (
    <div className="h-52 w-full @md:h-[25rem]">
      <VideoStage
        participants={PEOPLE}
        layout="spotlight"
        defaultPinnedId="a"
        renderMedia={(p) => <CameraPicture person={p.person} />}
      />
    </div>
  )
}
