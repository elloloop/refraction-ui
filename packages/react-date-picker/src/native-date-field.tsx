import * as React from 'react'
import {
  datePickerPresetsStyles,
  datePickerTriggerStyles,
  datePickerValueStyles,
  formatDate,
  fromDateFieldValue,
  toDateFieldValue,
} from '@refraction-ui/date-picker'
import { cn } from '@refraction-ui/shared'
import type { DateFieldProps } from './date-picker.js'
import { DatePresets } from './date-presets.js'

/** The date field of the browser, with its own calendar. */
export const NativeDateField = React.forwardRef<HTMLInputElement, DateFieldProps>(function NativeDateField(
  {
    value,
    onChange,
    onClear,
    minDate,
    maxDate,
    showTime = false,
    format,
    formatDate: writeDate,
    presets,
    presetsLabel,
    today,
    className,
    disabled = false,
    id,
    // The browser has its own words, language and week.
    locale: _locale,
    weekStartsOn: _weekStartsOn,
    labels: _labels,
    invalidMessage: _invalidMessage,
    onInvalidChange: _onInvalidChange,
    ...props
  },
  ref,
) {
  const generatedId = React.useId()
  // Presets point at the input they fill, so it needs an id.
  const inputId = id ?? (presets?.length ? generatedId : undefined)
  // The browser writes the date in its own form: yours stands beside it.
  const written = value && (writeDate?.(value) ?? (format && formatDate(value, format, showTime)))

  return (
    <>
      <input
        ref={ref}
        id={inputId}
        type={showTime ? 'datetime-local' : 'date'}
        className={cn(datePickerTriggerStyles, className)}
        data-empty={value ? undefined : ''}
        data-readonly={props.readOnly ? '' : undefined}
        value={toDateFieldValue(value, showTime)}
        min={toDateFieldValue(minDate, showTime)}
        max={toDateFieldValue(maxDate, showTime)}
        onChange={(event) => {
          const date = fromDateFieldValue(event.target.value)
          if (date) onChange(date)
          else onClear()
        }}
        disabled={disabled}
        {...props}
      />
      {written ? <span className={datePickerValueStyles}>{written}</span> : null}
      <DatePresets
        className={datePickerPresetsStyles}
        inputId={inputId}
        value={value}
        presets={presets}
        presetsLabel={presetsLabel}
        today={today}
        minDate={minDate}
        maxDate={maxDate}
        showTime={showTime}
        disabled={disabled || Boolean(props.readOnly)}
        onChoose={onChange}
      />
    </>
  )
})
