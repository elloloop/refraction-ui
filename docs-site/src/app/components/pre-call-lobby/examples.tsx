'use client'

import * as React from 'react'
import { PreCallLobby } from '@refraction-ui/react-pre-call-lobby'
import { CameraPicture } from '../video-tile/pictures'

interface PreCallLobbyExamplesProps {
  section: 'basic' | 'camera-off' | 'with-devices'
}

const CAMERAS = [
  { id: 'cam1', label: 'Built-in camera' },
  { id: 'cam2', label: 'Desk webcam' },
]
const MICROPHONES = [
  { id: 'mic1', label: 'Built-in microphone' },
  { id: 'mic2', label: 'Wireless earbuds' },
]
const SPEAKERS = [
  { id: 'spk1', label: 'Built-in speakers' },
  { id: 'spk2', label: 'Wireless earbuds' },
]

export function PreCallLobbyExamples({ section }: PreCallLobbyExamplesProps) {
  if (section === 'basic') {
    return <Lobby person="leaf" micLevel={0.4} />
  }

  if (section === 'camera-off') {
    return <Lobby person="sky" micLevel={0.3} startWithCamera={false} />
  }

  if (section === 'with-devices') {
    return <Lobby person="sand" micLevel={0.6} devices />
  }

  return null
}

interface LobbyProps {
  person: React.ComponentProps<typeof CameraPicture>['person']
  micLevel: number
  startWithCamera?: boolean
  devices?: boolean
}

function Lobby({ person, micLevel, startWithCamera = true, devices = false }: LobbyProps) {
  const [cameraOn, setCameraOn] = React.useState(startWithCamera)
  const [micOn, setMicOn] = React.useState(true)
  const [joined, setJoined] = React.useState(false)
  const [selected, setSelected] = React.useState({ camera: 'cam1', microphone: 'mic1', speaker: 'spk1' })

  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      <PreCallLobby
        cameraOn={cameraOn}
        micOn={micOn}
        micLevel={micOn ? micLevel : 0}
        previewSlot={<CameraPicture person={person} />}
        cameras={devices ? CAMERAS : undefined}
        microphones={devices ? MICROPHONES : undefined}
        speakers={devices ? SPEAKERS : undefined}
        selectedCamera={selected.camera}
        selectedMicrophone={selected.microphone}
        selectedSpeaker={selected.speaker}
        onToggleCamera={() => setCameraOn((on) => !on)}
        onToggleMic={() => setMicOn((on) => !on)}
        onDeviceChange={(kind, id) => setSelected((now) => ({ ...now, [kind]: id }))}
        joinLabel={joined ? 'Joining…' : 'Join now'}
        onJoin={() => setJoined(true)}
      />
    </div>
  )
}
