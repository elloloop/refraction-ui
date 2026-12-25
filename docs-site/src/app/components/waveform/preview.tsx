import { Waveform } from '@refraction-ui/react-waveform'
import { Face } from '../cast'
import { speech } from './samples'

/** What the components page shows for Waveform: a voice being recorded. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 @md:p-5">
      <div className="flex items-center gap-3">
        <Face who="ada" size="sm" />
        <p className="text-sm font-medium text-foreground">Ada is speaking</p>
        <p className="ms-auto flex items-center gap-2 text-sm tabular-nums text-muted-foreground">
          <span className="size-2 rounded-full bg-destructive" />
          0:24
        </p>
      </div>
      <div className="mt-4 hidden @md:block">
        <Waveform samples={speech} barCount={96} height={88} paused />
      </div>
      <div className="mt-4 @md:hidden">
        <Waveform samples={speech} barCount={44} height={80} paused />
      </div>
    </div>
  )
}
