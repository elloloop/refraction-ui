import { PreCallLobby } from '@refraction-ui/react-pre-call-lobby'

export const off = <PreCallLobby cameraOn={false} micOn={false} aria-label="Before you join" className="w-full" />

export const devices = (
  <PreCallLobby
    cameraOn
    micOn
    micLevel={0.4}
    cameras={[{ id: 'desk', label: 'Desk camera' }]}
    microphones={[
      { id: 'studio', label: 'Studio microphone' },
      { id: 'built-in', label: 'Built-in microphone' },
    ]}
    speakers={[{ id: 'room', label: 'Room speaker' }]}
    selectedMicrophone="studio"
  />
)
