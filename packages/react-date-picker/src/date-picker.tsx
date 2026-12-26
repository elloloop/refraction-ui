import * as React from 'react'
import type { CalendarWeekday } from '@refraction-ui/react-calendar'
import type { DatePickerInvalidReason, DatePickerLabels, DatePreset } from '@refraction-ui/date-picker'
import { DateField } from './date-field.js'
import { NativeDateField } from './native-date-field.js'
import { useFormReset, useMergedRef } from './hooks.js'

export interface DatePickerProps
  extends Omit<React.InputHTMLAttributes<HTMLInputElement>, 'value' | 'defaultValue' | 'onChange' | 'type'> {
  /** The chosen date. Pass `undefined` for none; leave it out and the picker keeps the date itself. */
  value?: Date
  /** The date a picker without `value` starts with, and goes back to when its form is reset. */
  defaultValue?: Date
  onChange?: (date: Date) => void
  /** Called when the date is deleted from the field. */
  onClear?: () => void
  /** First day that can be chosen. */
  minDate?: Date
  /** Last day that can be chosen. */
  maxDate?: Date
  /** Also asks for a time. */
  showTime?: boolean
  /**
   * How the date is written, e.g. 'DD/MM/YYYY', in place of the form of the locale.
   * The browser's own field cannot follow it: with `native` it is shown beside the field.
   */
  format?: string
  /**
   * Writes the date in place of `format`, such as "18 juin 2026" in the language
   * of the reader. It is still typed in the form of `format`, or of the locale.
   */
  formatDate?: (date: Date) => string
  /** Shown while there is no date. Default: the form of the date, in the letters of the locale. */
  placeholder?: string
  /**
   * One-click dates above the days, in order: `createDefaultDatePresets()`
   * gives "Today", "Tomorrow" and "Next week", and callers can add their own.
   * Labels are shown as given, so pass them already translated. Choosing one
   * calls `onChange` with that day; with `showTime`, the time already chosen is kept.
   * With `native` they stand under the field.
   */
  presets?: readonly DatePreset[]
  /** Accessible name of the group of presets (default: "Date shortcuts"). */
  presetsLabel?: string
  /**
   * The reader's current date, which the calendar marks and presets resolve
   * against. Default: the current date when rendering, and again when a preset
   * is chosen. Pass it when server-rendering presets next to
   * `minDate`/`maxDate`, so the server and the browser agree on which ones are
   * disabled.
   */
  today?: Date
  /**
   * BCP 47 language of the calendar and of what is typed. Default: that of the
   * browser, after hydration (`en-US` on the server and while hydrating).
   */
  locale?: string
  /** First day of the week, 0 for Sunday. Default: that of the locale's region. */
  weekStartsOn?: CalendarWeekday
  /** The words that are not part of a date, to translate them. */
  labels?: Partial<DatePickerLabels>
  /** Shown under the field when what was typed is no date that can be chosen. Default: an English hint. Empty text shows none. */
  invalidMessage?: string | ((reason: DatePickerInvalidReason) => string)
  /**
   * Called with the reason when what was typed is rejected, and with null once
   * that is over. `onChange` is not called for it, so `value` is still the date
   * before: hold a save back meanwhile. A `native` field never calls it.
   */
  onInvalidChange?: (reason: DatePickerInvalidReason | null) => void
  /** Uses the browser's own date field and calendar, which look the same in every brand. */
  native?: boolean
}

/** What both fields get: the value is there or not, and somebody always listens. */
export interface DateFieldProps extends Omit<DatePickerProps, 'native' | 'defaultValue'> {
  onChange: (date: Date) => void
  onClear: () => void
}

/**
 * DatePicker: a field for a date, typed or chosen in a calendar.
 *
 * A click or the down arrow opens the calendar under the field; choosing a day,
 * Escape and a press outside close it. Typed dates are read in the order of the
 * locale, and ISO 8601 always. The ref and the attributes of an input go to the
 * `<input>`, `className` and `style` around it. `name` submits `YYYY-MM-DD`, or
 * `YYYY-MM-DDTHH:mm` with `showTime`.
 */
export const DatePicker = React.forwardRef<HTMLInputElement, DatePickerProps>(function DatePicker(props, forwardedRef) {
  const { native = false, value, defaultValue, onChange, onClear, ...field } = props
  const isControlled = 'value' in props
  const [ownValue, setOwnValue] = React.useState(defaultValue)

  const inputRef = React.useRef<HTMLInputElement | null>(null)
  const ref = useMergedRef(inputRef, forwardedRef)
  useFormReset(inputRef, () => setOwnValue(defaultValue))

  const Field = native ? NativeDateField : DateField
  return (
    <Field
      {...field}
      ref={ref}
      value={isControlled ? value : ownValue}
      onChange={(date) => {
        setOwnValue(date)
        onChange?.(date)
      }}
      onClear={() => {
        setOwnValue(undefined)
        onClear?.()
      }}
    />
  )
})
