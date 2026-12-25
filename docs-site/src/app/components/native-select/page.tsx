import { NativeSelectExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const props = [
  {
    name: 'size',
    type: "'sm' | 'default' | 'lg'",
    default: "'default'",
    description: 'Height and type size. It takes the place of the native `size`, the number of visible rows. On a touch screen the text is never under 16px, or a phone would zoom in; `--input-touch-font-size` sets another least size.',
  },
  {
    name: 'containerClassName',
    type: 'string',
    description: 'Classes for the wrapper around the select: its width and margins. `containerClass` in Astro.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the `<select>` itself. `class` in Astro.',
  },
  {
    name: 'children',
    type: 'ReactNode',
    description: '`<option>` and `<optgroup>` elements. An empty, disabled option is the placeholder.',
  },
  {
    name: '...props',
    type: 'SelectHTMLAttributes',
    description: '`value`, `defaultValue`, `onChange`, `name`, `disabled`, `required`, `aria-invalid` and the rest go to the `<select>`, which also gets the ref.',
  },
]

const usageCode = `import { useState } from 'react'
import { NativeSelect } from '@refraction-ui/react'

export function DeliveryTime() {
  const [time, setTime] = useState('sat-10')

  return (
    <label>
      Delivery time
      <NativeSelect name="time" value={time} onChange={(e) => setTime(e.target.value)}>
        <optgroup label="Saturday">
          <option value="sat-10">Saturday, 10 to 12</option>
          <option value="sat-14">Saturday, 14 to 16</option>
        </optgroup>
        <optgroup label="Sunday">
          <option value="sun-11">Sunday, 11 to 13</option>
          <option value="sun-17">Sunday, 17 to 19</option>
        </optgroup>
      </NativeSelect>
    </label>
  )
}`

const astroUsageCode = `---
import { NativeSelect } from '@refraction-ui/astro'
---

<label>
  Delivery time
  <NativeSelect name="time">
    <optgroup label="Saturday">
      <option value="sat-10">Saturday, 10 to 12</option>
      <option value="sat-14">Saturday, 14 to 16</option>
    </optgroup>
    <optgroup label="Sunday">
      <option value="sun-11">Sunday, 11 to 13</option>
      <option value="sun-17">Sunday, 17 to 19</option>
    </optgroup>
  </NativeSelect>
</label>`

const brandCode = `/* Once for the whole app, or on any element around it. */
:root {
  --rfr-native-select-radius: 0;
  --rfr-native-select-height: 3rem;
  --rfr-native-select-padding-x: 1rem;
  --rfr-native-select-border: hsl(var(--foreground));
  --rfr-native-select-ring: hsl(var(--primary));
  --rfr-native-select-shadow: none;
}`

export default function NativeSelectPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Native Select</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The browser&rsquo;s own select in the look of the other fields. It opens the platform&rsquo;s picker on a phone, finds an option as you type and submits with its form. For a list you style yourself, use Select.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Options are ordinary <code className={code}>&lt;option&gt;</code> and{' '}
          <code className={code}>&lt;optgroup&gt;</code> elements.
        </p>
        <NativeSelectExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>sm</code>, <code className={code}>default</code> and{' '}
          <code className={code}>lg</code> are as high as an Input of the same size.
        </p>
        <NativeSelectExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">
          An empty, disabled option is the placeholder and reads as one until something is chosen.{' '}
          <code className={code}>aria-invalid</code> marks the field; put the reason next to it and name it in{' '}
          <code className={code}>aria-describedby</code>.
        </p>
        <NativeSelectExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, height, type and shadow are custom properties; the open list is the platform&rsquo;s own. Each one left out follows the theme;{' '}
          <code className={code}>nativeSelectTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={props} />
      </section>
    </div>
  )
}
