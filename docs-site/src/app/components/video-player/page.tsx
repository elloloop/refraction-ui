import { VideoPlayerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'rounded-sm bg-muted px-1.5 py-0.5 font-mono text-xs text-foreground'

const videoProps = [
  { name: 'src', type: 'string', description: 'Where the video is. Without it the player says `Coming soon`.' },
  { name: 'poster', type: 'string', description: 'The picture shown until the video first plays.' },
  { name: 'autoPlay', type: 'boolean', default: 'false', description: 'Starts by itself. Most browsers allow this only when `muted` is set too. In Astro it is `autoplay`.' },
  { name: 'muted', type: 'boolean', default: 'false', description: 'Starts without sound.' },
  { name: 'controls', type: 'boolean', default: 'true', description: 'Shows the play button, the bar and its slider. Without it a press on the picture is yours to handle.' },
  { name: 'size', type: "'sm' | 'md' | 'lg' | 'full'", default: "'full'", description: 'How wide the player gets: 384, 672 or 896 pixels, or as wide as its parent. It gives way where there is less room.' },
  { name: 'labels', type: 'Partial<VideoPlayerLabels>', description: 'The words the player shows and says: `player`, `play`, `pause`, `replay`, `mute`, `unmute`, `position`, `time`, `loading`, `error` and `empty`. In Astro `time` is a text, `{position} of {duration}`.' },
  { name: 'onStateChange', type: "(state: VideoState) => void", description: 'Called when the video starts, waits, stops, ends or cannot be loaded. In Astro it is the event `rfr-state-change`.' },
  { name: 'aria-label', type: 'string', description: 'What the video is about, for assistive technology.' },
  { name: 'className', type: 'string', description: 'Classes of the player. It keeps 16:9, unless you say otherwise here. In Astro it is `class`.' },
]

const usageCode = `import { VideoPlayer } from '@refraction-ui/react'

export function Tour() {
  return <VideoPlayer src="/tour.mp4" poster="/tour.jpg" aria-label="Product tour" />
}`

const astroCode = `---
import { VideoPlayer } from '@refraction-ui/astro'
---

<VideoPlayer src="/tour.mp4" poster="/tour.jpg" aria-label="Product tour" />`

const brandCode = `/* Once for the whole app, or on any element around some players. */
:root {
  --rfr-video-player-radius: 0px;
  --rfr-video-player-control-bg: hsl(var(--primary));
  --rfr-video-player-control-bg-hover: hsl(var(--primary) / 0.9);
  --rfr-video-player-control-fg: hsl(var(--primary-foreground));
  --rfr-video-player-control-border: transparent;
  --rfr-video-player-control-radius: var(--button-radius);
  --rfr-video-player-play-size: 5rem;
  --rfr-video-player-bar-radius: 0px;
  --rfr-slider-thumb-radius: 0px;
}`

export default function VideoPlayerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Video Player</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          One video with a play button over its picture, and a bar below it with play, sound, a
          slider and the time. While it plays the controls step aside, and return when the pointer
          moves, at a tap, or when the keyboard reaches them.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Press anywhere on the picture to play it, and again to pause. On the slider the arrow keys
          move by five seconds.
        </p>
        <VideoPlayerExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">On any picture</h2>
        <p className="text-sm text-muted-foreground">
          The bar and the play button have a surface of their own, so they read as well over snow
          as over night. Where the player is narrow, the time goes first and the slider after it.
        </p>
        <VideoPlayerExamples section="pictures" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">No video yet</h2>
        <p className="text-sm text-muted-foreground">
          Leave out <code className={code}>src</code> to hold the place of a video that is still to
          come.
        </p>
        <VideoPlayerExamples section="empty" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A video that fails</h2>
        <p className="text-sm text-muted-foreground">
          One that cannot be loaded says so in the same place, and a screen reader is told. Pass
          another <code className={code}>src</code> to try again.
        </p>
        <VideoPlayerExamples section="error" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The corners, the shade over the picture, and the fill, corners, size and shadow of the bar
          and the play button are custom properties. The slider has those of{' '}
          <code className={code}>Slider</code>. Each one left out follows the theme;{' '}
          <code className={code}>videoPlayerTokens</code> lists them all.
        </p>
        <VideoPlayerExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={videoProps} />
      </section>
    </div>
  )
}
