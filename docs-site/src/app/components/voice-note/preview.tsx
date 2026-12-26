import { DemoVoiceNote } from './demo-clip'

/** What the components page shows for Voice Note. */
export default function Preview() {
  return (
    <div className="w-full max-w-72">
      <DemoVoiceNote startAt={5} />
    </div>
  )
}
