import * as React from 'react'
import {
  createPreCallLobby,
  getDevicePrompt,
  micLevelToBars,
  preCallLobbyVariants,
  preCallCameraVariants,
  preCallCameraPlaceholderClass,
  preCallCameraPlaceholderIconClass,
  preCallDeviceRowClass,
  preCallDeviceLabelClass,
  preCallDeviceFieldClass,
  preCallDeviceSelectClass,
  preCallDeviceIconClass,
  preCallMicRowClass,
  preCallMicMeterClass,
  preCallMicBarVariants,
  preCallMicBarHeights,
  preCallControlsRowClass,
  preCallTogglesClass,
  preCallToggleVariants,
  preCallToggleIconClass,
  preCallJoinButtonClass,
  type MediaDeviceOption,
} from '@refraction-ui/pre-call-lobby'
import { cn } from '@refraction-ui/shared'
import { CameraIcon, CameraOffIcon, ChevronDownIcon, MicIcon, MicOffIcon } from './icons.js'

export type { MediaDeviceOption }

const MIC_BAR_COUNT = preCallMicBarHeights.length

type DeviceKind = 'camera' | 'microphone' | 'speaker'

export interface PreCallLobbyProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect'> {
  /** Whether the camera is on. */
  cameraOn: boolean
  /** Whether the microphone is on. */
  micOn: boolean
  /** Called when the user toggles the camera. */
  onToggleCamera?: () => void
  /** Called when the user toggles the microphone. */
  onToggleMic?: () => void
  /** Current microphone level (0..1). */
  micLevel?: number
  /** Available cameras. */
  cameras?: MediaDeviceOption[]
  /** Available microphones. */
  microphones?: MediaDeviceOption[]
  /** Available speakers. */
  speakers?: MediaDeviceOption[]
  /** Currently selected camera id. */
  selectedCamera?: string
  /** Currently selected microphone id. */
  selectedMicrophone?: string
  /** Currently selected speaker id. */
  selectedSpeaker?: string
  /** Called when the user changes a device. */
  onDeviceChange?: (kind: DeviceKind, deviceId: string) => void
  /** Slot rendered inside the camera preview area when the camera is on. */
  previewSlot?: React.ReactNode
  /** Label for the join button. */
  joinLabel?: string
  /** Called when the user clicks the join button. */
  onJoin?: () => void
}

/** One device picker: the browser's own list, drawn as a field. Nothing to pick from, nothing drawn. */
function DevicePicker({
  kind,
  label,
  devices,
  selected,
  onDeviceChange,
}: {
  kind: DeviceKind
  label: string
  devices: MediaDeviceOption[]
  selected?: string
  onDeviceChange?: PreCallLobbyProps['onDeviceChange']
}) {
  if (devices.length === 0) return null
  const known = devices.some((d) => d.id === selected)
  return (
    <label className={preCallDeviceRowClass}>
      <span className={preCallDeviceLabelClass}>{label}</span>
      <span className={preCallDeviceFieldClass}>
        <select
          className={preCallDeviceSelectClass}
          // An id that is not in the list shows the prompt, not the first device.
          value={selected === undefined || known ? selected : ''}
          defaultValue={selected === undefined ? '' : undefined}
          onChange={(e) => onDeviceChange?.(kind, e.target.value)}
          data-testid={`${kind}-select`}
        >
          {!known && (
            <option value="" disabled hidden>
              {getDevicePrompt(kind)}
            </option>
          )}
          {devices.map((d) => (
            <option key={d.id} value={d.id}>
              {d.label}
            </option>
          ))}
        </select>
        <ChevronDownIcon className={preCallDeviceIconClass} />
      </span>
    </label>
  )
}

/**
 * PreCallLobby — device-check panel shown before joining a meeting.
 *
 * Renders a camera preview, mic level meter, device selectors for camera /
 * microphone / speaker, toggle buttons for cam and mic, and a primary join CTA.
 * Logic and styles come from the headless `@refraction-ui/pre-call-lobby` core.
 * All device controls are plain HTML elements — no external component deps.
 */
export const PreCallLobby = React.forwardRef<HTMLDivElement, PreCallLobbyProps>(
  function PreCallLobby(
    {
      cameraOn,
      micOn,
      onToggleCamera,
      onToggleMic,
      micLevel = 0,
      cameras = [],
      microphones = [],
      speakers = [],
      selectedCamera,
      selectedMicrophone,
      selectedSpeaker,
      onDeviceChange,
      previewSlot,
      joinLabel = 'Join',
      onJoin,
      className,
      ...props
    },
    ref,
  ) {
    const api = createPreCallLobby({ cameraOn, micOn })
    const litBars = micLevelToBars(micLevel, MIC_BAR_COUNT)

    return (
      <div
        ref={ref}
        className={cn(preCallLobbyVariants(), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {/* Camera preview */}
        <div className={preCallCameraVariants({ camera: cameraOn ? 'on' : 'off' })}>
          {cameraOn && previewSlot ? (
            previewSlot
          ) : (
            <div
              className={preCallCameraPlaceholderClass}
              data-testid={cameraOn ? 'no-preview-placeholder' : 'camera-off-placeholder'}
            >
              {cameraOn ? (
                <CameraIcon className={preCallCameraPlaceholderIconClass} strokeWidth={1.5} />
              ) : (
                <CameraOffIcon className={preCallCameraPlaceholderIconClass} strokeWidth={1.5} />
              )}
              <span>{cameraOn ? 'No preview' : 'Camera is off'}</span>
            </div>
          )}
        </div>

        {/* Camera and microphone toggles, and the microphone level */}
        <div className={preCallControlsRowClass}>
          <div className={preCallTogglesClass}>
            <button
              type="button"
              aria-label={cameraOn ? 'Turn camera off' : 'Turn camera on'}
              aria-pressed={cameraOn}
              className={preCallToggleVariants({ active: cameraOn ? 'true' : 'false' })}
              onClick={onToggleCamera}
              data-testid="camera-toggle"
            >
              {cameraOn ? (
                <CameraIcon className={preCallToggleIconClass} />
              ) : (
                <CameraOffIcon className={preCallToggleIconClass} />
              )}
            </button>

            <button
              type="button"
              aria-label={micOn ? 'Mute microphone' : 'Unmute microphone'}
              aria-pressed={micOn}
              className={preCallToggleVariants({ active: micOn ? 'true' : 'false' })}
              onClick={onToggleMic}
              data-testid="mic-toggle"
            >
              {micOn ? (
                <MicIcon className={preCallToggleIconClass} />
              ) : (
                <MicOffIcon className={preCallToggleIconClass} />
              )}
            </button>
          </div>

          <div className={preCallMicRowClass}>
            <span className={preCallDeviceLabelClass} aria-hidden="true">
              Mic
            </span>
            <div
              role="img"
              className={preCallMicMeterClass}
              aria-label={`Mic level: ${litBars} of ${MIC_BAR_COUNT}`}
            >
              {preCallMicBarHeights.map((height, i) => (
                <div
                  key={height}
                  data-testid={`mic-bar-${i}`}
                  data-lit={i < litBars ? 'true' : 'false'}
                  className={`${preCallMicBarVariants({ lit: i < litBars ? 'true' : 'false' })} ${height}`}
                />
              ))}
            </div>
          </div>
        </div>

        {/* Device pickers */}
        <DevicePicker
          kind="camera"
          label="Camera"
          devices={cameras}
          selected={selectedCamera}
          onDeviceChange={onDeviceChange}
        />
        <DevicePicker
          kind="microphone"
          label="Microphone"
          devices={microphones}
          selected={selectedMicrophone}
          onDeviceChange={onDeviceChange}
        />
        <DevicePicker
          kind="speaker"
          label="Speaker"
          devices={speakers}
          selected={selectedSpeaker}
          onDeviceChange={onDeviceChange}
        />

        {/* Join button */}
        <button
          type="button"
          className={preCallJoinButtonClass}
          onClick={onJoin}
          data-testid="join-button"
        >
          {joinLabel}
        </button>
      </div>
    )
  },
)
