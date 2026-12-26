import * as React from 'react'
import { flushSync } from 'react-dom'
import { datePickerTimeInputStyles, datePickerTimeStyles, type DateText } from '@refraction-ui/date-picker'
import { cn } from '@refraction-ui/shared'

export interface TimeFieldProps {
  value?: Date
  /** What is being typed, or was and is no time; null while the field shows the time of `value`. */
  typed: string | null
  time: DateText['time']
  label: string
  /** The words that say why the time was rejected, when it was. */
  messageId?: string
  /** Called with what is typed, and with null for Escape, which drops it. */
  onType: (typed: string | null) => void
  /** Called when the typing is over. */
  onCommit: () => void
  /** Called with the whole minutes since midnight that an arrow key leads to. */
  onStep: (minutes: number) => void
  /** Called for Enter, which closes the calendar. */
  onDone: () => void
}

/** The time of the chosen day, under the days. */
export function TimeField({ value, typed, time, label, messageId, onType, onCommit, onStep, onDone }: TimeFieldProps) {
  const id = React.useId()

  return (
    <div className={datePickerTimeStyles}>
      <label htmlFor={id}>{label}</label>
      <input
        id={id}
        type="text"
        autoComplete="off"
        spellCheck={false}
        className={cn(datePickerTimeInputStyles, 'ms-auto w-24')}
        placeholder={time.placeholder}
        aria-invalid={messageId ? true : undefined}
        aria-describedby={messageId}
        value={typed ?? (value ? time.format(value) : '')}
        onChange={(event) => onType(event.target.value)}
        onBlur={onCommit}
        onKeyDown={(event) => {
          if (event.key === 'ArrowUp' || event.key === 'ArrowDown') {
            event.preventDefault()
            onStep(time.step(typed ?? '', event.key === 'ArrowUp' ? 1 : -1, value))
          } else if (event.key === 'Enter') {
            event.preventDefault()
            onDone()
          } else if (event.key === 'Escape') {
            // Before the focus leaves, which would take what was typed.
            flushSync(() => onType(null))
          }
        }}
      />
    </div>
  )
}
