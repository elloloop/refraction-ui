import { VideoGrid } from '@refraction-ui/react-video-grid'
import type { VideoTileData } from '@refraction-ui/react-video-grid'
import { CameraPicture, type Person } from '../video-tile/pictures'

const PEOPLE: (VideoTileData & { person: Person })[] = [
  { id: 'a', name: 'Noor', person: 'sky', speaking: true },
  { id: 'b', name: 'Theo', person: 'sand' },
  { id: 'c', name: 'Imani', person: 'leaf', micState: 'muted' },
  { id: 'd', name: 'Mina', person: 'night' },
]

/** What the components page shows for VideoGrid. */
export default function Preview() {
  return (
    <div className="w-full max-w-[19rem]">
      <VideoGrid layout="grid" participants={PEOPLE} renderMedia={(p) => <CameraPicture person={p.person} />} />
    </div>
  )
}
