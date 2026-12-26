'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import {
  CallControls,
  CallControlButton,
  callControlsMenuTriggerClass,
  type CallControlsProps,
} from '@refraction-ui/react-call-controls'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuTrigger,
} from '@refraction-ui/react-dropdown-menu'
import { ReactionTray, type ReactionTrayOption } from '@refraction-ui/react-reaction-tray'
import { CameraPicture, type Person } from '../video-tile/pictures'
import { CallIcon } from './icons'

interface CallControlsExamplesProps {
  section: 'dock' | 'narrow' | 'devices' | 'buttons'
}

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4'

export function CallControlsExamples({ section }: CallControlsExamplesProps) {
  if (section === 'dock') {
    return (
      <div className={card}>
        <DockExample people={['leaf', 'sky', 'night']} />
      </div>
    )
  }

  if (section === 'narrow') {
    return (
      <div className={`${card} sm:p-8`}>
        <div
          data-testid="call-controls-narrow-frame"
          className="mx-auto w-full max-w-[22.5rem] rounded-[var(--radius)] border border-border bg-background p-3"
        >
          <DockExample people={['clay']} />
        </div>
      </div>
    )
  }

  if (section === 'devices') {
    return (
      <div className={`${card} sm:p-8`}>
        <DevicesExample />
      </div>
    )
  }

  return (
    <div className={`${card} sm:p-8`}>
      <ButtonsExample />
    </div>
  )
}

/** One on/off control whose state lives in the example, as a call app's would. */
function useToggle(initial: boolean): [boolean, () => void] {
  const [value, setValue] = React.useState(initial)
  return [value, () => setValue((v) => !v)]
}

/** What is there once you have left. */
function LeftTheCall({ onRejoin }: { onRejoin: () => void }) {
  return (
    <div className="flex flex-col items-center gap-3 py-4">
      <p className="text-sm font-medium text-foreground">You left the call.</p>
      <Button size="sm" variant="outline" autoFocus onClick={onRejoin}>
        Join again
      </Button>
    </div>
  )
}

const REACTIONS: ReactionTrayOption[] = [
  { id: 'clap', glyph: '\u{1F44F}', label: 'Clapping' },
  { id: 'thumbs-up', glyph: '\u{1F44D}', label: 'Thumbs up' },
  { id: 'heart', glyph: '\u{2764}\u{FE0F}', label: 'Heart' },
  { id: 'joy', glyph: '\u{1F602}', label: 'Tears of joy' },
  { id: 'party', glyph: '\u{1F389}', label: 'Party' },
]

/** A call: the others' cameras, and the dock below them. */
function DockExample({ people: others }: { people: Person[] }) {
  const [mic, toggleMic] = useToggle(true)
  const [camera, toggleCamera] = useToggle(false)
  const [sharing, toggleSharing] = useToggle(true)
  const [hand, toggleHand] = useToggle(false)
  const [captions, toggleCaptions] = useToggle(true)
  const [recording, toggleRecording] = useToggle(false)
  const [chat, toggleChat] = useToggle(false)
  const [people, togglePeople] = useToggle(false)
  const [reaction, setReaction] = React.useState('')
  const [reactionsAnchor, setReactionsAnchor] = React.useState<HTMLElement | null>(null)
  const [left, setLeft] = React.useState(false)

  const status = [
    `Mic ${mic ? 'on' : 'off'}`,
    `camera ${camera ? 'on' : 'off'}`,
    sharing ? 'sharing' : 'not sharing',
    hand ? 'hand raised' : null,
    captions ? 'captions on' : null,
    recording ? 'recording' : null,
    chat ? 'chat open' : null,
    people ? 'participants open' : null,
    reaction ? `you sent ${reaction}` : null,
  ]
    .filter(Boolean)
    .join(' · ')

  const props: CallControlsProps = {
    mic: { active: mic, onToggle: toggleMic },
    camera: { active: camera, onToggle: toggleCamera },
    screenShare: { active: sharing, onToggle: toggleSharing },
    hand: { active: hand, onToggle: toggleHand },
    reactions: {
      onOpen: (anchor) => setReactionsAnchor((open) => (open ? null : anchor)),
      expanded: reactionsAnchor !== null,
    },
    captions: { active: captions, onToggle: toggleCaptions },
    record: { active: recording, onToggle: toggleRecording },
    chat: { active: chat, onToggle: toggleChat, count: 3 },
    people: { active: people, onToggle: togglePeople, count: others.length + 1 },
    onLeave: () => {
      setReactionsAnchor(null)
      setLeft(true)
    },
  }

  if (left) return <LeftTheCall onRejoin={() => setLeft(false)} />

  return (
    <div className="flex flex-col items-center gap-4">
      <div className="flex w-full gap-2">
        {others.map((person) => (
          <div key={person} className="aspect-video min-w-0 flex-1 overflow-hidden rounded-[var(--radius)] [&_svg]:size-full">
            <CameraPicture person={person} />
          </div>
        ))}
      </div>
      {reactionsAnchor && (
        <ReactionTray
          autofocus
          options={REACTIONS}
          aria-label="Send a reaction"
          onSelected={(option) => {
            setReaction(String(option.glyph))
            setReactionsAnchor(null)
            reactionsAnchor.focus()
          }}
        />
      )}
      <CallControls {...props} />
      <p className="text-center text-sm text-muted-foreground">{status}</p>
    </div>
  )
}

const MICROPHONES = ['Built-in microphone', 'USB headset', 'Studio microphone']
const CAMERAS = ['Built-in camera', 'Desk camera']

function ChevronUpIcon() {
  return (
    <svg
      xmlns="http://www.w3.org/2000/svg"
      width={14}
      height={14}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.4"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="m18 15-6-6-6 6" />
    </svg>
  )
}

/** A device picker for a capsule slot, built from DropdownMenu. */
function DeviceMenu({
  label,
  devices,
  selected,
  onSelect,
}: {
  label: string
  devices: string[]
  selected: string
  onSelect: (device: string) => void
}) {
  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <button type="button" aria-label={`${label} options`} title={`${label} options`} className={callControlsMenuTriggerClass}>
          <ChevronUpIcon />
        </button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="start">
        <DropdownMenuLabel>{label}</DropdownMenuLabel>
        {devices.map((device) => (
          <DropdownMenuItem
            key={device}
            role="menuitemradio"
            aria-checked={device === selected}
            onSelect={() => onSelect(device)}
          >
            <span aria-hidden="true" className="inline-flex w-4">
              {device === selected && (
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <path d="M20 6 9 17l-5-5" />
                </svg>
              )}
            </span>
            {device}
          </DropdownMenuItem>
        ))}
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

function DevicesExample() {
  const [mic, toggleMic] = useToggle(true)
  const [camera, toggleCamera] = useToggle(true)
  const [microphone, setMicrophone] = React.useState(MICROPHONES[0]!)
  const [cameraDevice, setCameraDevice] = React.useState(CAMERAS[0]!)

  return (
    <div className="flex flex-col items-center gap-4">
      <CallControls
        mic={{
          active: mic,
          onToggle: toggleMic,
          menu: <DeviceMenu label="Microphone" devices={MICROPHONES} selected={microphone} onSelect={setMicrophone} />,
        }}
        camera={{
          active: camera,
          onToggle: toggleCamera,
          menu: <DeviceMenu label="Camera" devices={CAMERAS} selected={cameraDevice} onSelect={setCameraDevice} />,
        }}
      />
      <p className="text-center text-sm text-muted-foreground">
        {microphone} · {cameraDevice}
      </p>
    </div>
  )
}

/** A bar of buttons, each of them put there by the page. */
function ButtonsExample() {
  const [mic, toggleMic] = useToggle(true)
  const [camera, toggleCamera] = useToggle(false)
  const [sharing, toggleSharing] = useToggle(true)
  const [left, setLeft] = React.useState(false)

  if (left) return <LeftTheCall onRejoin={() => setLeft(false)} />

  return (
    <div className="flex justify-center">
      <CallControls>
        <CallControlButton
          label="Microphone"
          icon={<CallIcon name={mic ? 'mic' : 'micOff'} />}
          tone={mic ? 'default' : 'destructive'}
          pressed={mic}
          onClick={toggleMic}
        />
        <CallControlButton
          label="Camera"
          icon={<CallIcon name={camera ? 'camera' : 'cameraOff'} />}
          tone={camera ? 'default' : 'destructive'}
          pressed={camera}
          onClick={toggleCamera}
        />
        <CallControlButton
          label="Share screen"
          icon={<CallIcon name="share" />}
          tone={sharing ? 'active' : 'default'}
          pressed={sharing}
          onClick={toggleSharing}
        />
        <CallControlButton label="Leave call" tone="destructive" onClick={() => setLeft(true)} />
      </CallControls>
    </div>
  )
}
