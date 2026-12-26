import { VideoPlayer } from '@refraction-ui/react-video-player'

export const muted = <VideoPlayer src="/hills.mp4" poster="/hills.jpg" className="w-full" />
export const withoutControls = <VideoPlayer src="/hills.mp4" controls={false} aria-label="Hills by day" />
export const german = (
  <VideoPlayer src="/hills.mp4" size="md" labels={{ player: 'Vorschau', play: 'Abspielen', mute: 'Ton aus', position: 'Stelle' }} />
)
export const withoutVideo = <VideoPlayer aria-label="Hills by night" />
