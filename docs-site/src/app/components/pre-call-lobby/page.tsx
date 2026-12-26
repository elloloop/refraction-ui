import { PreCallLobbyExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const preCallLobbyProps = [
  {
    name: 'cameraOn',
    type: 'boolean',
    description: 'Whether the camera is on.',
  },
  {
    name: 'micOn',
    type: 'boolean',
    description: 'Whether the microphone is on.',
  },
  {
    name: 'onToggleCamera',
    type: '() => void',
    description: 'Called when the camera button is pressed.',
  },
  {
    name: 'onToggleMic',
    type: '() => void',
    description: 'Called when the microphone button is pressed.',
  },
  {
    name: 'micLevel',
    type: 'number',
    default: '0',
    description: 'How loud the microphone hears you, from 0 to 1. The bars beside the buttons show it.',
  },
  {
    name: 'cameras',
    type: 'MediaDeviceOption[]',
    default: '[]',
    description: 'The cameras to choose from, each `{ id, label }`. Without any, the list is not shown.',
  },
  {
    name: 'microphones',
    type: 'MediaDeviceOption[]',
    default: '[]',
    description: 'The microphones to choose from. Without any, the list is not shown.',
  },
  {
    name: 'speakers',
    type: 'MediaDeviceOption[]',
    default: '[]',
    description: 'The speakers to choose from. Without any, the list is not shown.',
  },
  {
    name: 'selectedCamera',
    type: 'string',
    description: 'The id of the camera in use. Without one the list asks to choose a camera.',
  },
  {
    name: 'selectedMicrophone',
    type: 'string',
    description: 'The id of the microphone in use. Without one the list asks to choose a microphone.',
  },
  {
    name: 'selectedSpeaker',
    type: 'string',
    description: 'The id of the speaker in use. Without one the list asks to choose a speaker.',
  },
  {
    name: 'onDeviceChange',
    type: "(kind: 'camera' | 'microphone' | 'speaker', deviceId: string) => void",
    description: 'Called when another device is picked, with its kind and its id.',
  },
  {
    name: 'previewSlot',
    type: 'React.ReactNode',
    description: 'What fills the preview while the camera is on, such as a `<video>`. In Astro it is the slot named `preview`.',
  },
  {
    name: 'joinLabel',
    type: 'string',
    default: "'Join'",
    description: 'Text of the join button.',
  },
  {
    name: 'onJoin',
    type: '() => void',
    description: 'Called when the join button is pressed.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the lobby.',
  },
]

const usageCode = `import { useState } from 'react'
import { PreCallLobby } from '@refraction-ui/react'

// The stream and the level come from your call library or from getUserMedia.
export function MeetingLobby({ stream, micLevel, onJoin }) {
  const [cameraOn, setCameraOn] = useState(true)
  const [micOn, setMicOn] = useState(true)

  return (
    <PreCallLobby
      cameraOn={cameraOn}
      micOn={micOn}
      micLevel={micOn ? micLevel : 0}
      onToggleCamera={() => setCameraOn((on) => !on)}
      onToggleMic={() => setMicOn((on) => !on)}
      previewSlot={
        <video autoPlay muted playsInline ref={(video) => { if (video) video.srcObject = stream }} />
      }
      joinLabel="Join now"
      onJoin={() => onJoin({ cameraOn, micOn })}
    />
  )
}`

const astroCode = `---
import { PreCallLobby } from '@refraction-ui/astro'
---

<PreCallLobby id="lobby" joinLabel="Join now">
  <video slot="preview" autoplay muted playsinline></video>
</PreCallLobby>

<script>
  const lobby = document.querySelector('#lobby')
  const join = lobby.querySelector(':scope > button')

  lobby.querySelector('video').srcObject = await navigator.mediaDevices.getUserMedia({ video: true })
  join.addEventListener('click', () => location.assign('/meeting'))
</script>`

const devicesCode = `const [camera, setCamera] = useState('cam1')

<PreCallLobby
  cameraOn
  micOn
  cameras={[
    { id: 'cam1', label: 'Built-in camera' },
    { id: 'cam2', label: 'Desk webcam' },
  ]}
  selectedCamera={camera}
  onDeviceChange={(kind, id) => {
    if (kind === 'camera') setCamera(id)
  }}
/>`

const brandCode = `.our-app {
  --rfr-pre-call-lobby-radius: 1.75rem;
  --rfr-pre-call-lobby-preview-radius: 1rem;
  --rfr-pre-call-lobby-width: 24rem;
  --rfr-pre-call-lobby-level-fg: hsl(var(--success));
}`

export default function PreCallLobbyPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Pre-Call Lobby</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The last stop before a video call: see yourself, check that the microphone hears you, choose your devices,
          and join.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          The two buttons turn the camera and the microphone on and off. The bars beside them rise as the microphone
          hears you.
        </p>
        <PreCallLobbyExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The lobby draws what you tell it and calls you back; the camera and the microphone stay with your call
          library. In Astro it is drawn on the server, so a script on the page does what its buttons should do.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Camera off</h2>
        <p className="text-sm text-muted-foreground">
          While <code className="text-xs bg-muted px-1 rounded">cameraOn</code> is{' '}
          <code className="text-xs bg-muted px-1 rounded">false</code>, the preview says so and the button turns red.
          Press it to start the camera.
        </p>
        <PreCallLobbyExamples section="camera-off" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Choosing devices</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className="text-xs bg-muted px-1 rounded">cameras</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded">microphones</code> or{' '}
          <code className="text-xs bg-muted px-1 rounded">speakers</code> and a list for each appears.{' '}
          <code className="text-xs bg-muted px-1 rounded">onDeviceChange</code> tells you what was picked.
        </p>
        <PreCallLobbyExamples section="with-devices" />
        <CodeBlock frameworks={{ react: devicesCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every part follows the theme. To change one, set its custom property on the lobby or on
          anything around it. The toggles, lists and Join button follow the call bar, Select and
          Button, so what you set there shows here too;{' '}
          <code className="text-xs bg-muted px-1 rounded">preCallLobbyTokens</code>{' '}
          lists its own.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={preCallLobbyProps} />
      </section>
    </div>
  )
}
