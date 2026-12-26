import { CallControls, CallControlButton } from '@refraction-ui/react-call-controls'
import { CameraPicture, type Person } from '../video-tile/pictures'
import { CallIcon } from './icons'

const people: Person[] = ['leaf', 'dusk', 'sand']

/** What the components page shows for CallControls: the bar over the call it steers. */
export default function Preview() {
  return (
    <div className="relative w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border">
      <div className="grid h-44 grid-cols-2 gap-px @md:grid-cols-3 [&_svg]:size-full">
        {people.map((person, index) => (
          <div key={person} className={index === 2 ? 'hidden overflow-hidden @md:block' : 'overflow-hidden'}>
            <CameraPicture person={person} />
          </div>
        ))}
      </div>
      <div className="absolute inset-x-0 bottom-3 flex justify-center">
        <CallControls>
          <CallControlButton label="Mute" icon={<CallIcon name="mic" />} />
          <CallControlButton label="Stop camera" icon={<CallIcon name="camera" />} />
          <CallControlButton label="Stop sharing" icon={<CallIcon name="share" />} tone="active" pressed />
          <span className="hidden gap-2 @md:flex">
            <CallControlButton label="React" icon={<CallIcon name="react" />} />
            <CallControlButton label="More" icon={<CallIcon name="more" />} />
          </span>
          <CallControlButton label="Leave" icon={<CallIcon name="leave" />} tone="destructive" />
        </CallControls>
      </div>
    </div>
  )
}
