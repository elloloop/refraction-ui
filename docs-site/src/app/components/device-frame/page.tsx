import { DeviceFrameExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const deviceProps = [
  { name: 'device', type: "'iphone' | 'ipad' | 'android-phone' | 'android-tablet'", default: "'iphone'", description: 'Which device is drawn. Held upright, with its body, it is 375 × 812, 810 × 1080, 360 × 800 or 800 × 1280 pixels.' },
  { name: 'orientation', type: "'portrait' | 'landscape'", default: "'portrait'", description: 'How it is held.' },
  { name: 'children', type: 'ReactNode', description: 'What is on the screen. It is laid out at the real size of the device.' },
  { name: 'aria-label', type: 'string', description: 'What is on the screen, for a screen reader: it takes the whole frame for one picture.' },
  { name: 'className', type: 'string', description: 'More classes for the body of the device.' },
  { name: 'style', type: 'CSSProperties', description: 'Inline styles, applied after the size of the device so they can override it.' },
]

const usageCode = `import type { CSSProperties } from 'react'
import { DeviceFrame } from '@refraction-ui/react'

export function HomeScreen() {
  return (
    <DeviceFrame
      device="iphone"
      aria-label="The app's home screen on an iPhone"
      style={{ '--rfr-device-frame-scale': 0.5 } as CSSProperties}
    >
      <img src="/screenshot.png" alt="" className="h-full w-full object-cover" />
    </DeviceFrame>
  )
}`

const astroUsageCode = `---
import { DeviceFrame } from '@refraction-ui/astro'
---

<DeviceFrame
  device="iphone"
  aria-label="The app's home screen on an iPhone"
  style="--rfr-device-frame-scale: 0.5"
>
  <img src="/screenshot.png" alt="" class="h-full w-full object-cover" />
</DeviceFrame>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-device-frame-scale: 0.5;
  --rfr-device-frame-border: hsl(var(--foreground));
  --rfr-device-frame-border-width: 12px;
  --rfr-device-frame-shadow: none;
}`

export default function DeviceFramePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Device Frame</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A phone or a tablet around a screenshot or a live preview, laid out at the size of a real one.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          What is inside is laid out at the size of the device.{' '}
          <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">--rfr-device-frame-scale</code> then draws all of it
          smaller: the phones are at half their size, the iPad at two fifths.
        </p>
        <DeviceFrameExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Landscape</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">orientation=&quot;landscape&quot;</code> the
          device lies on its side, and the notch goes to the side with it.
        </p>
        <DeviceFrameExamples section="landscape" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The size, the body, the line around it, the corners, the shadow and the screen are custom properties. Each one left out follows
          the theme, or the device it draws, and a name that ends in a device, as in <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">--rfr-device-frame-radius-ipad</code>, is for that one alone;{' '}
          <code className="whitespace-nowrap text-xs bg-muted px-1 rounded-sm">deviceFrameTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={deviceProps} />
      </section>
    </div>
  )
}
