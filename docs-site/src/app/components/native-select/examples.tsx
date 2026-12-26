'use client'

import * as React from 'react'
import { NativeSelect } from '@refraction-ui/react-native-select'

interface NativeSelectExamplesProps {
  section: 'basic' | 'sizes' | 'states'
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8'
const field = 'flex min-w-0 flex-col gap-1.5 text-sm font-medium text-foreground'

const days = {
  Saturday: ['Saturday, 10 to 12', 'Saturday, 14 to 16'],
  Sunday: ['Sunday, 11 to 13', 'Sunday, 17 to 19'],
}

const rooms = ['Library', 'Garden room', 'Workshop']
const sizes = [
  { size: 'sm', label: 'Small' },
  { size: 'default', label: 'Default' },
  { size: 'lg', label: 'Large' },
] as const

const roomOptions = rooms.map((room) => <option key={room}>{room}</option>)

function DeliveryTime() {
  const [time, setTime] = React.useState(days.Saturday[0])

  return (
    <div className={frame}>
      <div className="mx-auto max-w-xs space-y-2">
        <label className={field}>
          Delivery time
          <NativeSelect
            containerClassName="w-full"
            className="font-normal"
            value={time}
            onChange={(e) => setTime(e.target.value)}
          >
            {Object.entries(days).map(([day, times]) => (
              <optgroup key={day} label={day}>
                {times.map((t) => (
                  <option key={t}>{t}</option>
                ))}
              </optgroup>
            ))}
          </NativeSelect>
        </label>
        <p className="text-sm text-muted-foreground" aria-live="polite">
          Your groceries arrive on {time}.
        </p>
      </div>
    </div>
  )
}

export function NativeSelectExamples({ section }: NativeSelectExamplesProps) {
  const errorId = React.useId()

  if (section === 'basic') return <DeliveryTime />

  if (section === 'sizes') {
    return (
      <div className={`${frame} grid items-end gap-4 sm:grid-cols-3`}>
        {sizes.map(({ size, label }) => (
          <label key={size} className={field}>
            {label}
            <NativeSelect size={size} containerClassName="w-full" className="font-normal" defaultValue="Garden room">
              {roomOptions}
            </NativeSelect>
          </label>
        ))}
      </div>
    )
  }

  if (section === 'states') {
    return (
      <div className={`${frame} grid items-start gap-4 sm:grid-cols-3`}>
        <label className={field}>
          Room
          <NativeSelect containerClassName="w-full" className="font-normal" defaultValue="">
            <option value="" disabled>
              Choose a room
            </option>
            {roomOptions}
          </NativeSelect>
        </label>
        <div className="min-w-0 space-y-1.5">
          <label className={field}>
            Second room
            <NativeSelect
              containerClassName="w-full"
              className="font-normal"
              defaultValue="Library"
              aria-invalid
              aria-describedby={errorId}
            >
              {roomOptions}
            </NativeSelect>
          </label>
          <p id={errorId} className="text-xs text-destructive-text">
            The library is taken at that hour.
          </p>
        </div>
        <label className={field}>
          Building
          <NativeSelect containerClassName="w-full" className="font-normal" disabled>
            <option>North house</option>
          </NativeSelect>
        </label>
      </div>
    )
  }

  return null
}
