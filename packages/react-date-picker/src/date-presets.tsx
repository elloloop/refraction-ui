import * as React from 'react'
import {
  datePickerPresetStyles,
  isDateOutOfRange,
  resolveDatePreset,
  resolveDatePresets,
  withTimeOf,
  DEFAULT_DATE_PRESETS_LABEL,
} from '@refraction-ui/date-picker'
import type { DateFieldProps } from './date-picker.js'

export interface DatePresetsProps
  extends Pick<DateFieldProps, 'value' | 'presets' | 'presetsLabel' | 'today' | 'minDate' | 'maxDate' | 'showTime' | 'disabled'> {
  /** Id of the field they fill. */
  inputId?: string
  className: string
  onChoose: (date: Date) => void
}

/** One-click dates of a field. */
export function DatePresets(props: DatePresetsProps) {
  const { value, presets, presetsLabel = DEFAULT_DATE_PRESETS_LABEL, today, minDate, maxDate, showTime, disabled, inputId, className, onChoose } = props
  if (!presets?.length) return null

  return (
    <div role="group" aria-label={presetsLabel} className={className} data-rfr-datepicker-presets="">
      {/* Resolved on every render, so what is disabled is right as of now. */}
      {resolveDatePresets(presets, { today: today ?? new Date(), minDate, maxDate }).map((preset) => (
        <button
          key={preset.id}
          type="button"
          className={datePickerPresetStyles}
          data-rfr-datepicker-preset={preset.id}
          aria-controls={inputId}
          disabled={disabled || preset.disabled}
          onClick={() => {
            // And again when chosen: a page left open past midnight must not pick yesterday's "Tomorrow".
            const day = resolveDatePreset(preset, today ?? new Date())
            if (!isDateOutOfRange(day, minDate, maxDate)) onChoose(showTime ? withTimeOf(day, value) : day)
          }}
        >
          {preset.label}
        </button>
      ))}
    </div>
  )
}
