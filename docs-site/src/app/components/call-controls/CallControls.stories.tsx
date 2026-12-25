import type * as React from 'react'
import { CallControls, CallControlButton, callControlsMenuTriggerClass } from '@refraction-ui/react-call-controls'
import { CallControlsExamples } from './examples'
import { CallIcon } from './icons'

const still = () => {}
const chevron = (
  <button type="button" aria-label="Devices" className={callControlsMenuTriggerClass}>
    <svg width={14} height={14} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="m18 15-6-6-6 6" />
    </svg>
  </button>
)

const meta = { title: 'Calls & Media/CallControls' }
export default meta

export const Dock = { render: () => <CallControlsExamples section="dock" /> }
export const NarrowDock = {
  render: () => <CallControlsExamples section="narrow" />,
}
export const DeviceMenus = {
  render: () => <CallControlsExamples section="devices" />,
}
export const OwnButtons = {
  render: () => <CallControlsExamples section="buttons" />,
}

export const Everything = {
  render: () => (
    <div className="flex flex-col items-center gap-10">
      {(['sm', 'md'] as const).map((size) => (
        <CallControls
          key={size}
          size={size}
          mic={{ active: false, onToggle: still, menu: chevron }}
          camera={{ active: true, onToggle: still, menu: chevron }}
          screenShare={{ active: true, onToggle: still }}
          hand={{ active: false, onToggle: still, count: 2 }}
          reactions={{ onOpen: still }}
          captions={{ active: false, onToggle: still, pending: true }}
          pip={{ active: false, onToggle: still }}
          record={{ active: true, onToggle: still }}
          chat={{ active: false, onToggle: still, count: 140 }}
          people={{ active: true, onToggle: still, count: 6 }}
          onLeave={still}
        />
      ))}
      <div className="flex w-full justify-center gap-10">
        <div className="w-80" dir="rtl">
          <CallControls
            mic={{ active: true, onToggle: still }}
            camera={{ active: false, onToggle: still }}
            chat={{ active: false, onToggle: still, count: 3 }}
            onLeave={still}
          />
        </div>
        <CallControls>
          <CallControlButton label="Mute" />
          <CallControlButton label="Speaker" tone="active" pressed />
          <CallControlButton label="Hold" disabled />
          <CallControlButton label="Hang up" tone="destructive" />
        </CallControls>
        <CallControls size="sm">
          <CallControlButton size="sm" label="Mute" icon={<CallIcon name="mic" size={18} />} />
          <CallControlButton size="sm" label="Share" icon={<CallIcon name="share" size={18} />} disabled />
          <CallControlButton size="sm" label="Hang up" tone="destructive" />
        </CallControls>
      </div>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      style={
        {
          '--rfr-call-controls-bg': 'hsl(var(--foreground))',
          '--rfr-call-controls-border': 'hsl(var(--background)/0.2)',
          '--rfr-call-controls-radius': '9999px',
          '--rfr-call-controls-button-bg': 'hsl(var(--background)/0.16)',
          '--rfr-call-controls-button-bg-hover': 'hsl(var(--background)/0.28)',
          '--rfr-call-controls-button-fg': 'hsl(var(--background))',
          '--rfr-call-controls-gap': '0.625rem',
          '--rfr-call-controls-leave-width': '5rem',
        } as React.CSSProperties
      }
    >
      <CallControls
        mic={{ active: true, onToggle: still, menu: chevron }}
        camera={{ active: false, onToggle: still }}
        screenShare={{ active: false, onToggle: still }}
        reactions={{ onOpen: still }}
        chat={{ active: false, onToggle: still, count: 3 }}
        onLeave={still}
      />
    </div>
  ),
}
