'use client'

import * as React from 'react'
import { IconButton, type IconButtonVariant } from '@refraction-ui/react-icon-button'
import { cast, Face } from '../cast'
import {
  AttachIcon,
  CameraIcon,
  CameraOffIcon,
  CloseIcon,
  LinkIcon,
  MicIcon,
  MicOffIcon,
  MoreIcon,
  SearchIcon,
  SendIcon,
  SettingsIcon,
  TrashIcon,
} from './icons'

export type IconButtonExampleSection =
  | 'basic'
  | 'variants'
  | 'sizes'
  | 'toggle'
  | 'tap-target'
  | 'disabled'

interface IconButtonExamplesProps {
  section: IconButtonExampleSection
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8'

// Draws the edge of the area that can be pressed, which has no look of its own.
const revealHitArea =
  '[&_[data-icon-button-hit-area]]:outline-dashed [&_[data-icon-button-hit-area]]:outline-1 [&_[data-icon-button-hit-area]]:outline-ring'

function BasicExample() {
  return (
    <div className={frame}>
      <div className="mx-auto flex max-w-md items-center gap-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-background py-2 pl-3 pr-2">
        <Face who="grace" size="sm" />
        <div className="min-w-0 flex-1">
          <p className="truncate text-sm font-medium leading-5 text-foreground">{cast.grace}</p>
          <p className="truncate text-xs leading-4 text-muted-foreground">Replies within an hour</p>
        </div>
        <div className="flex items-center gap-1" role="toolbar" aria-label="Conversation">
          <IconButton icon={<SearchIcon />} label="Search messages" />
          <IconButton icon={<SettingsIcon />} label="Conversation settings" />
          <IconButton icon={<MoreIcon />} label="More actions" />
        </div>
      </div>
    </div>
  )
}

function Caption({ children }: { children: React.ReactNode }) {
  return <span className="text-xs text-muted-foreground">{children}</span>
}

const VARIANTS: { variant: IconButtonVariant; label: string; icon: React.ReactNode }[] = [
  { variant: 'ghost', label: 'Close', icon: <CloseIcon /> },
  { variant: 'outline', label: 'Settings', icon: <SettingsIcon /> },
  { variant: 'secondary', label: 'Search', icon: <SearchIcon /> },
  { variant: 'soft', label: 'Attach a file', icon: <AttachIcon /> },
  { variant: 'default', label: 'Send', icon: <SendIcon /> },
  { variant: 'destructive', label: 'Delete', icon: <TrashIcon /> },
  { variant: 'link', label: 'Copy the link', icon: <LinkIcon /> },
]

function VariantsExample() {
  return (
    <div className={`${frame} flex flex-wrap gap-x-6 gap-y-4`}>
      {VARIANTS.map(({ variant, label, icon }) => (
        <div key={variant} className="flex min-w-16 flex-col items-center gap-2">
          <IconButton icon={icon} label={label} variant={variant} />
          <Caption>{variant}</Caption>
        </div>
      ))}
    </div>
  )
}

function SizesExample() {
  return (
    <div className={`${frame} flex flex-wrap items-end gap-x-6 gap-y-4`}>
      <div className="flex min-w-16 flex-col items-center gap-2">
        <IconButton icon={<SettingsIcon />} label="Settings" variant="outline" size="xs" />
        <Caption>xs</Caption>
      </div>
      <div className="flex min-w-16 flex-col items-center gap-2">
        <IconButton icon={<SettingsIcon />} label="Settings" variant="outline" size="sm" />
        <Caption>sm</Caption>
      </div>
      <div className="flex min-w-16 flex-col items-center gap-2">
        <IconButton icon={<SettingsIcon />} label="Settings" variant="outline" />
        <Caption>default</Caption>
      </div>
      <div className="flex min-w-16 flex-col items-center gap-2">
        <IconButton icon={<SettingsIcon />} label="Settings" variant="outline" iconSize={20} />
        <Caption>{'iconSize={20}'}</Caption>
      </div>
    </div>
  )
}

function ToggleExample() {
  const [muted, setMuted] = React.useState(true)
  const [cameraOff, setCameraOff] = React.useState(false)
  return (
    <div className={`${frame} space-y-4`}>
      <div className="flex items-center gap-3">
        {/* A ghost button has a pressed look of its own. */}
        <IconButton
          icon={muted ? <MicOffIcon /> : <MicIcon />}
          label="Mute microphone"
          pressed={muted}
          onClick={() => setMuted((m) => !m)}
        />
        {/* With another variant, change the variant too. */}
        <IconButton
          icon={cameraOff ? <CameraOffIcon /> : <CameraIcon />}
          label="Turn off camera"
          variant={cameraOff ? 'destructive' : 'outline'}
          pressed={cameraOff}
          onClick={() => setCameraOff((c) => !c)}
        />
      </div>
      <p className="text-sm text-muted-foreground">
        {`Microphone ${muted ? 'off' : 'on'}, camera ${cameraOff ? 'off' : 'on'}`}
      </p>
    </div>
  )
}

function TapTargetExample() {
  return (
    <div className={`${frame} flex flex-wrap items-center gap-8 ${revealHitArea}`}>
      <IconButton icon={<CloseIcon />} label="Close" variant="outline" size="xs" />
      <IconButton icon={<CloseIcon />} label="Close" variant="outline" size="sm" />
      <IconButton icon={<CloseIcon />} label="Close" variant="outline" />
      <IconButton icon={<CloseIcon />} label="Close" variant="outline" minTapTarget={56} />
    </div>
  )
}

function DisabledExample() {
  return (
    <div className={`${frame} flex items-center gap-3`}>
      <IconButton icon={<SendIcon />} label="Send" variant="default" disabled />
      <IconButton icon={<AttachIcon />} label="Attach a file" variant="outline" disabled />
      <IconButton icon={<TrashIcon />} label="Delete" disabled />
    </div>
  )
}

export function IconButtonExamples({ section }: IconButtonExamplesProps) {
  switch (section) {
    case 'basic':
      return <BasicExample />
    case 'variants':
      return <VariantsExample />
    case 'sizes':
      return <SizesExample />
    case 'toggle':
      return <ToggleExample />
    case 'tap-target':
      return <TapTargetExample />
    case 'disabled':
      return <DisabledExample />
    default:
      return null
  }
}
