import type * as React from 'react'
import { PreCallLobby } from '@refraction-ui/react-pre-call-lobby'
import { CameraPicture } from '../video-tile/pictures'
import { PreCallLobbyExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Calls & Media/PreCallLobby' }
export default meta

export const Basic = { render: () => <PreCallLobbyExamples section="basic" /> }
export const CameraOff = { render: () => <PreCallLobbyExamples section="camera-off" /> }
export const WithDevices = { render: () => <PreCallLobbyExamples section="with-devices" /> }

export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start justify-center gap-6">
      <div className="w-80">
        <PreCallLobby cameraOn micOn micLevel={1} joinLabel="Join" />
      </div>
      <div className="w-80">
        <PreCallLobby
          cameraOn={false}
          micOn={false}
          cameras={[{ id: 'a', label: 'Conference room camera with a very long name on the north wall' }]}
          selectedCamera="a"
          joinLabel="Join"
        />
      </div>
      <div className="w-80" dir="rtl">
        <PreCallLobby
          cameraOn
          micOn={false}
          micLevel={0.3}
          previewSlot={<CameraPicture person="sky" />}
          speakers={[{ id: 'a', label: 'Built-in speakers' }]}
          selectedSpeaker="a"
          joinLabel="Join"
        />
      </div>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      style={
        {
          '--rfr-pre-call-lobby-bg': 'hsl(var(--foreground))',
          '--rfr-pre-call-lobby-label-fg': 'hsl(var(--background)/0.8)',
          '--rfr-pre-call-lobby-border': 'transparent',
          '--rfr-pre-call-lobby-radius': '1.75rem',
          '--rfr-pre-call-lobby-preview-radius': '1rem',
          '--rfr-pre-call-lobby-level-fg': 'hsl(var(--background))',
          '--rfr-pre-call-lobby-level-bg': 'hsl(var(--background)/0.3)',
          '--rfr-pre-call-lobby-width': '24rem',
          '--rfr-select-radius': '0.75rem',
          '--rfr-button-radius': '9999px',
        } as React.CSSProperties
      }
    >
      <PreCallLobby
        cameraOn
        micOn
        micLevel={0.6}
        previewSlot={<CameraPicture person="dusk" />}
        microphones={[{ id: 'a', label: 'Built-in microphone' }]}
        selectedMicrophone="a"
        joinLabel="Join now"
      />
    </div>
  ),
}
