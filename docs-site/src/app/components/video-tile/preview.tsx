import { VideoTile } from '@refraction-ui/react-video-tile'
import { CameraPicture } from './pictures'

/** What the components page shows for VideoTile. */
export default function Preview() {
  return (
    <div className="w-full max-w-[17.5rem]">
      <VideoTile name="Noor Haddad" speaking handRaised mediaSlot={<CameraPicture person="sky" />} />
    </div>
  )
}
