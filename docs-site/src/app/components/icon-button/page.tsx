import { IconButtonExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const iconButtonProps = [
  {
    name: 'icon',
    type: 'React.ReactNode',
    description: 'The icon, usually an SVG. It takes the size of `iconSize`.',
  },
  {
    name: 'label',
    type: 'string',
    description:
      'Required. What the button does, in words: a screen reader says it and the tooltip shows it.',
  },
  {
    name: 'showTooltip',
    type: 'boolean',
    default: 'true',
    description: 'Show `label` as a tooltip under the pointer and on keyboard focus.',
  },
  {
    name: 'shortcutHint',
    type: 'string',
    description:
      'Keys that do the same, such as `Mod+K`: `Mod` is ⌘ on a Mac and Ctrl elsewhere. The tooltip shows them after the label, and a screen reader is told. Your app listens for them, with `useShortcut` for example.',
  },
  {
    name: 'variant',
    type: "'default' | 'primary' | 'secondary' | 'outline' | 'ghost' | 'soft' | 'tertiary' | 'destructive' | 'link'",
    default: "'ghost'",
    description: "The look, as on Button. `primary` is another name for `default`.",
  },
  {
    name: 'size',
    type: "'xs' | 'sm' | 'default'",
    default: "'default'",
    description: "The heights of Button, as wide as they are high: 28, 32 and 40 px where the theme's fields are 40 px high.",
  },
  {
    name: 'iconSize',
    type: 'number',
    default: '14 (xs) / 16',
    description: 'Size of the icon in pixels. It grows with the text size of the browser.',
  },
  {
    name: 'minTapTarget',
    type: 'number',
    default: '44',
    description:
      'The smallest area to press, in pixels. It can be larger than the button and moves nothing.',
  },
  {
    name: 'pressed',
    type: 'boolean',
    description:
      'Whether a toggle is on. Sets `aria-pressed`, and `data-state` to `on` or `off`. Leave it out for a plain button.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Turns the button off, and its tooltip with it.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the button.',
  },
  {
    name: '...props',
    type: 'ButtonHTMLAttributes',
    description:
      'Everything else a `<button>` takes, such as `onClick`, `type` or `ref`.',
  },
]

const usageCode = `import { useState } from 'react'
import { IconButton } from '@refraction-ui/react'
import { Mic, MicOff, PhoneOff } from 'lucide-react'

export function CallToolbar({ onLeave }: { onLeave: () => void }) {
  const [muted, setMuted] = useState(false)

  return (
    <div role="toolbar" aria-label="Call controls" className="flex gap-1">
      <IconButton
        icon={muted ? <MicOff /> : <Mic />}
        label="Mute microphone"
        pressed={muted}
        onClick={() => setMuted(!muted)}
      />
      <IconButton icon={<PhoneOff />} label="Leave call" variant="destructive" onClick={onLeave} />
    </div>
  )
}`

const shortcutCode = `import { IconButton, useShortcut } from '@refraction-ui/react'
import { Search } from 'lucide-react'

export function SearchButton({ onSearch }: { onSearch: () => void }) {
  useShortcut({ shortcut: 'Mod+K', onTrigger: onSearch })

  return <IconButton icon={<Search />} label="Search" shortcutHint="Mod+K" onClick={onSearch} />
}`

const brandCode = `/* Once for the whole app, or on any element around some icon buttons. */
:root {
  --rfr-icon-button-radius: 9999px;
  --rfr-icon-button-height: 2.75rem;
  --rfr-icon-button-icon-size: 1.25rem;
  --rfr-icon-button-bg-pressed: hsl(var(--foreground));
  --rfr-icon-button-fg-pressed: hsl(var(--background));
  --rfr-icon-button-shadow-pressed: none;
}`

export default function IconButtonPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Icon Button</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A button that is only an icon, and still says what it does. Its label is the tooltip and what a screen
          reader says, it is easy to press at every size, and it can stay on, like Mute in a call.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In a header</h2>
        <p className="text-sm text-muted-foreground">
          Point at a button, or go to it with Tab, to see its label. Without a{' '}
          <code className={code}>variant</code> it is <code className={code}>ghost</code>: quiet until you reach it.
        </p>
        <IconButtonExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Variants</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>variant</code> gives it the looks of Button.
        </p>
        <IconButtonExamples section="variants" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>size</code> sets the button and its icon, and{' '}
          <code className={code}>iconSize</code> the icon alone.
        </p>
        <IconButtonExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">On and off</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>pressed</code> says whether it is on. Keep the label the same and change the icon, so
          the difference shows without colour. A ghost button has a pressed look of its own; for the others, change
          the <code className={code}>variant</code> as well.
        </p>
        <IconButtonExamples section="toggle" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Easy to press</h2>
        <p className="text-sm text-muted-foreground">
          However small the button looks, at least 44 × 44 pixels around it react to a finger. The dashed lines
          show that area; the last one is larger, with <code className={code}>minTapTarget</code>. Leave room
          between buttons so that their areas do not overlap.
        </p>
        <IconButtonExamples section="tap-target" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled</h2>
        <p className="text-sm text-muted-foreground">
          A disabled button shows no tooltip, and Tab skips it.
        </p>
        <IconButtonExamples section="disabled" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With a shortcut</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>shortcutHint</code> puts the keys in the tooltip, after the label, and tells a screen
          reader of them.
        </p>
        <CodeBlock code={shortcutCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Corners, sizes, the focus outline and the pressed look have custom properties of their own;{' '}
          <code className={code}>iconButtonTokens</code> lists them all. The colours of each variant are those of
          Button, <code className={code}>--rfr-button-*</code>. What you leave out follows the theme.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            It is a real <code className={code}>&lt;button&gt;</code>: Tab reaches it, Enter and Space press it.
            Screen readers say the label and skip the icon.
          </li>
          <li>
            The tooltip shows under the pointer and on keyboard focus, and Esc hides it. Screen readers skip it, so
            they say the label once.
          </li>
          <li>
            At least 44 × 44 pixels react to a press, whatever the size of the button.
          </li>
          <li>
            A toggle is announced as pressed or not, so its label stays the same: &ldquo;Mute microphone&rdquo;.
          </li>
          <li>
            Keyboard focus has a clear outline, and nothing moves for people who ask for less motion.
          </li>
        </ul>
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={iconButtonProps} />
      </section>
    </div>
  )
}
