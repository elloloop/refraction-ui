import type * as React from 'react'
import { PreCallLobby } from '@refraction-ui/react-pre-call-lobby'
import { CameraPicture } from '../video-tile/pictures'

/** Closer together than the real panel, to fit the frame. */
const small = {
  '--rfr-pre-call-lobby-padding-x': '0.75rem',
  '--rfr-pre-call-lobby-padding-y': '0.75rem',
  '--rfr-pre-call-lobby-gap': '0.625rem',
  '--rfr-call-controls-button-size': '2rem',
  '--rfr-call-controls-icon-size': '1rem',
  '--rfr-button-height-lg': '2rem',
} as React.CSSProperties

/** What the components page shows for PreCallLobby. */
export default function Preview() {
  return (
    <div className="w-full max-w-[14rem]" style={small}>
      <PreCallLobby cameraOn micOn micLevel={0.6} previewSlot={<CameraPicture person="leaf" />} joinLabel="Join now" />
    </div>
  )
}
