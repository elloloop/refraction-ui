'use client'

import { useSyncExternalStore } from 'react'
import { flushSync } from 'react-dom'
import { useTheme } from '@refraction-ui/react-theme'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { sweep } from '@/lib/site-theme'
import { Icon } from './icons'

const modes = [
  { value: 'light', label: 'Light', icon: 'sun' },
  { value: 'dark', label: 'Dark', icon: 'moon' },
  { value: 'system', label: 'System', icon: 'screen' },
] as const

type Mode = (typeof modes)[number]['value']

const never = () => () => {}

export function ModeToggle({ className }: { className?: string }) {
  const { mode, setMode } = useTheme()
  // The stored mode is only known in the browser, so the first drawing marks none.
  const ready = useSyncExternalStore(never, () => true, () => false)

  return (
    <SegmentedControl
      size="sm"
      aria-label="Color mode"
      value={ready ? mode : ''}
      onValueChange={(next) => sweep(() => flushSync(() => setMode(next as Mode)))}
      className={`shrink-0 [--rfr-segmented-control-item-height-sm:1.75rem] ${className ?? ''}`}
    >
      {modes.map(({ value, label, icon }) => (
        <SegmentedControlItem key={value} value={value} aria-label={label} title={label} className="px-1.5">
          <Icon name={icon} />
        </SegmentedControlItem>
      ))}
    </SegmentedControl>
  )
}
