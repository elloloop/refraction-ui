import { CallControlsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const callControlsProps = [
  { name: 'mic', type: 'CallControlsMediaToggle', description: 'The microphone. It is red with a struck-through icon while it is off, and always stays in the bar.' },
  { name: 'camera', type: 'CallControlsMediaToggle', description: 'The camera, in the same way.' },
  { name: 'screenShare', type: 'CallControlsToggle', description: 'Sharing your screen. This and the next five are the call actions: in a dock under 600 px they move into More controls.' },
  { name: 'hand', type: 'CallControlsToggle', description: 'Raising your hand; `count` can say how many are up.' },
  { name: 'reactions', type: 'CallControlsReactions', description: 'Opens your reaction picker.' },
  { name: 'captions', type: 'CallControlsToggle', description: 'Live captions.' },
  { name: 'pip', type: 'CallControlsToggle', description: 'Picture in picture. Leave it out where the browser has none.' },
  { name: 'record', type: 'CallControlsToggle', description: 'Recording. It is red while it runs.' },
  { name: 'chat', type: 'CallControlsToggle', description: 'The chat panel; `count` is for unread messages. This and `people` move into More controls too.' },
  { name: 'people', type: 'CallControlsToggle', description: 'The panel of participants; `count` is for how many are in the call.' },
  { name: 'onLeave', type: '() => void', description: 'Called to leave the call. Without it there is no leave button.' },
  { name: 'children', type: 'ReactNode', description: 'Buttons of your own. In a dock they come after the panels. In Astro they are the only way to fill the bar, beside `controls`.' },
  { name: 'controls', type: 'CallControlItem[]', description: 'Astro only: plain buttons as data, each with `id`, `label` and, if you like, `icon` (a character), `tone` and `pressed`.' },
  { name: 'size', type: "'sm' | 'md'", default: "'md'", description: 'Size of the bar and of the buttons it draws.' },
  { name: 'labels', type: 'Partial<CallControlsLabels>', default: 'English', description: 'Every name, for translation: `toolbar`, which also names a bar that has only `children`, the groups `media`, `actions` and `panels`, each control by its prop, `leave`, `more`, and `withCount(label, count)`.' },
  { name: 'icons', type: 'CallControlsIcons', description: 'Icons of your own, by control. There are also `micOff`, `cameraOff`, `leave`, `more` and `check`.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the bar. It is `class` in Astro.' },
  { name: 'containerClassName', type: 'string', description: 'Added to the element around a dock. It is as wide as its place, and that width decides when the dock gets short.' },
]

const toggleProps = [
  { name: 'active', type: 'boolean', description: 'Whether it is on: the microphone live, the screen shared, the panel open. Required.' },
  { name: 'onToggle', type: '() => void', description: 'Called when it is pressed, in the bar or in More controls. Required.' },
  { name: 'pending', type: 'boolean', default: 'false', description: 'A change is on its way. The control is dimmed and does nothing, but keeps the focus.' },
  { name: 'count', type: 'number', description: 'A number over the icon, 99+ from 100 on. It is read with the name, as in “Chat (3)”.' },
  { name: 'menu', type: 'ReactNode', description: 'Only for `mic` and `camera`: the button of a device menu, joined to the control.' },
]

const reactionsProps = [
  { name: 'onOpen', type: '(anchor: HTMLElement) => void', description: 'Opens your picker. `anchor` is the button to put it at: the one for reactions, or More controls in a short dock. Required.' },
  { name: 'expanded', type: 'boolean', description: 'Whether your picker is open, for screen readers.' },
  { name: 'pending', type: 'boolean', default: 'false', description: 'It cannot be used right now.' },
]

const callControlButtonProps = [
  { name: 'label', type: 'string', description: 'The name of the button. It is shown when there is no icon. Required.' },
  { name: 'icon', type: 'ReactNode', description: 'The icon, in a round button.' },
  { name: 'tone', type: "'default' | 'active' | 'destructive'", default: "'default'", description: '`active` for something that is on, `destructive` for leaving and for a microphone or camera that is off.' },
  { name: 'pressed', type: 'boolean', description: 'For a button that switches something: whether it is on. Leave it out for any other.' },
  { name: 'size', type: "'sm' | 'md'", default: "'md'", description: 'Size of the button. Give it the size of its bar.' },
  { name: '...props', type: 'ButtonHTMLAttributes', description: 'Everything else goes to the `<button>`, such as `onClick` and `disabled`.' },
]

const usageCode = `import { useState } from 'react'
import { CallControls } from '@refraction-ui/react'

export function CallDock({ onLeave }: { onLeave: () => void }) {
  const [mic, setMic] = useState(true)
  const [camera, setCamera] = useState(false)
  const [chat, setChat] = useState(false)

  return (
    <CallControls
      mic={{ active: mic, onToggle: () => setMic(!mic) }}
      camera={{ active: camera, onToggle: () => setCamera(!camera) }}
      chat={{ active: chat, onToggle: () => setChat(!chat), count: 3 }}
      onLeave={onLeave}
    />
  )
}`

const astroCode = `---
import { CallControls, callControlButtonVariants } from '@refraction-ui/astro'
import Microphone from '../icons/microphone.svg'
---

<CallControls id="call">
  <button type="button" aria-label="Microphone" aria-pressed="true" class={callControlButtonVariants()}>
    <Microphone width="20" height="20" aria-hidden="true" />
  </button>
  <button
    type="button"
    data-leave
    class={callControlButtonVariants({ tone: 'destructive', content: 'text' })}
  >
    Leave call
  </button>
</CallControls>

<script>
  document.querySelector('#call [data-leave]')?.addEventListener('click', () => {
    window.location.assign('/')
  })
</script>`

const devicesCode = `import {
  CallControls,
  callControlsMenuTriggerClass,
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from '@refraction-ui/react'

const microphoneMenu = (
  <DropdownMenu>
    <DropdownMenuTrigger asChild>
      <button type="button" aria-label="Microphone options" className={callControlsMenuTriggerClass}>
        <ChevronUpIcon />
      </button>
    </DropdownMenuTrigger>
    <DropdownMenuContent>
      {microphones.map((device) => (
        <DropdownMenuItem
          key={device.id}
          role="menuitemradio"
          aria-checked={device.id === selected}
          onSelect={() => setSelected(device.id)}
        >
          {device.label}
        </DropdownMenuItem>
      ))}
    </DropdownMenuContent>
  </DropdownMenu>
)

<CallControls
  mic={{ active: mic, onToggle: toggleMic, menu: microphoneMenu }}
  camera={{ active: camera, onToggle: toggleCamera, menu: cameraMenu }}
/>`

const buttonsCode = `<CallControls>
  <CallControlButton
    label="Microphone"
    icon={mic ? <MicIcon /> : <MicOffIcon />}
    tone={mic ? 'default' : 'destructive'}
    pressed={mic}
    onClick={toggleMic}
  />
  <CallControlButton label="Leave call" tone="destructive" onClick={leave} />
</CallControls>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
.our-call {
  --rfr-call-controls-bg: hsl(var(--foreground));
  --rfr-call-controls-border: hsl(var(--background) / 0.2);
  --rfr-call-controls-radius: 9999px;
  --rfr-call-controls-button-bg: hsl(var(--background) / 0.16);
  --rfr-call-controls-button-bg-hover: hsl(var(--background) / 0.28);
  --rfr-call-controls-button-fg: hsl(var(--background));
}`

export default function CallControlsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Call Controls</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The bar at the bottom of a call: microphone and camera, the actions of the call, its panels, and a way out. It
          shows the state your app gives it and tells you what was pressed.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Call dock</h2>
        <p className="text-sm text-muted-foreground">
          Pass a control and it is there; leave it out and it is not. What is on lights up, a microphone or a camera that
          is off is red with a struck-through icon, and a count sits over its icon.
        </p>
        <CallControlsExamples section="dock" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The sound and the picture stay in your call library. In Astro the bar takes buttons of your own, because every
          control of the dock needs a handler.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Narrow dock</h2>
        <p className="text-sm text-muted-foreground">
          Where the dock has less than 600 px, on a phone or beside an open panel, the actions and panels move into More
          controls, which opens above the bar. A dot on it says that one of them has a count.
        </p>
        <CallControlsExamples section="narrow" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Device menus</h2>
        <p className="text-sm text-muted-foreground">
          The microphone and the camera take a <code className="text-xs bg-muted px-1 rounded-sm">menu</code>, joined to them into one capsule. Give its button{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">callControlsMenuTriggerClass</code>, and it fills its half and takes the colour of the control.
        </p>
        <CallControlsExamples section="devices" />
        <CodeBlock code={devicesCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Buttons of your own</h2>
        <p className="text-sm text-muted-foreground">
          For another set of controls, fill the bar with <code className="text-xs bg-muted px-1 rounded-sm">CallControlButton</code>. With an icon it is
          round, without one it shows its label. Keep the label the same while it is on and off;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">pressed</code> says which.
        </p>
        <CallControlsExamples section="buttons" />
        <CodeBlock code={buttonsCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Keyboard and screen readers</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The bar is a toolbar named “Call controls”, and its groups are named “Audio and video”, “Call actions” and
            “Panels”. Every button is a stop for the Tab key. In React the left and right arrows, Home and End move
            between them too.
          </li>
          <li>
            A control keeps one name and says whether it is on. A count is read with the name, as in “Chat (3)”.
          </li>
          <li>
            More controls opens with the focus on its first row, and the up and down arrows move from there. Choosing a
            row or pressing Escape closes it and brings the focus back; a press outside closes it too.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The bar, its buttons and its counts are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">callControlsTokens</code> lists them all. More controls looks like
          every other menu and follows <code className="text-xs bg-muted px-1 rounded-sm">menuTokens</code>.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">CallControls</h3>
        <PropsTable props={callControlsProps} />
        <h3 className="text-sm font-semibold text-foreground">CallControlsToggle and CallControlsMediaToggle</h3>
        <PropsTable props={toggleProps} />
        <h3 className="text-sm font-semibold text-foreground">CallControlsReactions</h3>
        <PropsTable props={reactionsProps} />
        <h3 className="text-sm font-semibold text-foreground">CallControlButton</h3>
        <PropsTable props={callControlButtonProps} />
      </section>
    </div>
  )
}
