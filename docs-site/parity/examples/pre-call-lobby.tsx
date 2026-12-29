import * as React from 'react'
import { PreCallLobby, type PreCallLobbyProps } from '@refraction-ui/react-pre-call-lobby'
import type { Examples } from '../main'

const none = () => {}
const cameras = [{ id: 'c1', label: 'Built-in camera' }, { id: 'c2', label: 'Desk camera' }]
const microphones = [{ id: 'm1', label: 'Built-in microphone' }, { id: 'm2', label: 'Headset with a very long name that does not fit in the field at all' }]
const speakers = [{ id: 's1', label: 'Built-in speakers' }, { id: 's2', label: 'Headphones' }]

const Lobby = (props: Partial<PreCallLobbyProps>) => (
  <PreCallLobby cameraOn micOn onToggleCamera={none} onToggleMic={none} onJoin={none} onDeviceChange={none} {...props} />
)

const examples: Examples = {
  ready: () => (
    <Lobby micLevel={0.6} cameras={cameras} microphones={microphones} speakers={speakers} selectedCamera="c1" selectedMicrophone="m2" selectedSpeaker="s1" />
  ),
  off: () => <Lobby cameraOn={false} micOn={false} />,
  loud: () => <Lobby micLevel={1} cameras={cameras} microphones={microphones} joinLabel="Join the design review" />,
  preview: () => (
    <Lobby
      micLevel={0.2}
      previewSlot={<div style={{ width: '100%', height: '100%', background: '#64748b', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>Your picture</div>}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <Lobby cameraOn={false} micLevel={0.5} microphones={microphones} selectedMicrophone="m1" />
    </div>
  ),
}
export default examples
