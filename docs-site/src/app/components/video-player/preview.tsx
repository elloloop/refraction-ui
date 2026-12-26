import { VideoPlayer } from '@refraction-ui/react-video-player'
import { dayPoster, sampleClip } from './sample-media'

/** What the components page shows for VideoPlayer. */
export default function Preview() {
  return <VideoPlayer className="w-full max-w-[17.5rem]" src={sampleClip} poster={dayPoster} aria-label="Hills by day" />
}
