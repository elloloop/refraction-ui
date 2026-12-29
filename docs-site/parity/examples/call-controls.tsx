import * as React from 'react'
import { CallControlButton, CallControls, callControlsMenuTriggerClass } from '@refraction-ui/react-call-controls'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuTrigger,
} from '@refraction-ui/react-dropdown-menu'
import type { Examples } from '../main'

const none = () => {}
const sized = (path: string) => (
  <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d={path} />
  </svg>
)
const plus = sized('M5 12h14M12 5v14')
const mail = sized('M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM22 7l-10 6L2 7')
const toggle = (active: boolean, count?: number) => ({ active, onToggle: none, count })

const Full = () => (
  <CallControls
    mic={toggle(true)}
    camera={toggle(false)}
    screenShare={toggle(false)}
    hand={toggle(true, 2)}
    reactions={{ onOpen: none }}
    captions={toggle(true)}
    pip={toggle(false)}
    record={toggle(true)}
    chat={toggle(false, 3)}
    people={toggle(true, 12)}
    onLeave={none}
  />
)

const Menu = ({ label }: { label: string }) => (
  <DropdownMenu>
    <DropdownMenuTrigger asChild>
      <button type="button" aria-label={`${label} options`} title={`${label} options`} className={callControlsMenuTriggerClass}>
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
          <path d="m18 15-6-6-6 6" />
        </svg>
      </button>
    </DropdownMenuTrigger>
    <DropdownMenuContent align="start">
      <DropdownMenuLabel>{label}</DropdownMenuLabel>
      <DropdownMenuItem>Built-in</DropdownMenuItem>
      <DropdownMenuItem>Desk headset</DropdownMenuItem>
    </DropdownMenuContent>
  </DropdownMenu>
)

const examples: Examples = {
  dock: () => (
    <div style={{ paddingTop: 480 }}>
      <Full />
    </div>
  ),
  devices: () => (
    <div style={{ paddingTop: 200 }}>
      <CallControls
        mic={{ ...toggle(true), menu: <Menu label="Microphone" /> }}
        camera={{ ...toggle(false), menu: <Menu label="Camera" /> }}
        onLeave={none}
      />
    </div>
  ),
  small: () => (
    <CallControls size="sm" mic={toggle(false)} camera={toggle(true)} screenShare={toggle(true)} chat={toggle(false, 120)} onLeave={none} />
  ),
  buttons: () => (
    <CallControls>
      <CallControlButton label="Add someone" icon={plus} />
      <CallControlButton label="Send notes" icon={mail} tone="active" pressed />
      <CallControlButton label="Stop" icon={plus} tone="destructive" />
      <CallControlButton label="Unavailable" icon={mail} disabled />
      <CallControlButton label="Leave" tone="destructive" />
    </CallControls>
  ),
  pending: () => (
    <CallControls mic={{ active: true, onToggle: none, pending: true }} camera={toggle(true)} screenShare={{ active: false, onToggle: none, pending: true }} />
  ),
  rtl: () => (
    <div dir="rtl" style={{ paddingTop: 480 }}>
      <Full />
    </div>
  ),
}
export default examples
