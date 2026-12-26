import * as React from 'react'
import { flushSync } from 'react-dom'
import { Calendar, resolveWeekStart } from '@refraction-ui/react-calendar'
import {
  clampToRange,
  createDateText,
  datePickerButtonStyles,
  datePickerCalendarStyles,
  datePickerDropdownStyles,
  datePickerFieldStyles,
  datePickerMessageStyles,
  datePickerPopoverPresetsStyles,
  datePickerRootStyles,
  focusDays,
  holdBesideField,
  isDateOutOfRange,
  keepTabInside,
  onPressOutside,
  toDateFieldValue,
  withMinutes,
  withTimeOf,
  DEFAULT_DATE_PICKER_LABELS,
  type DatePickerInvalidReason,
} from '@refraction-ui/date-picker'
import { cn } from '@refraction-ui/shared'
import type { DateFieldProps } from './date-picker.js'
import { DatePresets } from './date-presets.js'
import { useFormReset, useIsomorphicLayoutEffect, useLocale, useMergedRef } from './hooks.js'
import { TimeField } from './time-field.js'

/** A field that dates are typed into, with a calendar that opens under it. */
export const DateField = React.forwardRef<HTMLInputElement, DateFieldProps>(function DateField(
  {
    value,
    onChange,
    onClear,
    minDate,
    maxDate,
    showTime = false,
    format,
    formatDate,
    placeholder,
    presets,
    presetsLabel,
    today,
    locale: localeProp,
    weekStartsOn,
    labels,
    invalidMessage,
    onInvalidChange,
    name,
    id,
    className,
    style,
    disabled = false,
    readOnly = false,
    onKeyDown,
    onClick,
    onPointerDown,
    onMouseDown,
    'aria-describedby': describedBy,
    'aria-invalid': isMarkedInvalid,
    ...props
  },
  forwardedRef,
) {
  const baseId = React.useId()
  const popoverId = `${baseId}-calendar`
  const messageId = `${baseId}-message`
  // Presets point at the input they fill, so it needs an id.
  const inputId = id ?? (presets?.length ? `${baseId}-input` : undefined)

  const rootRef = React.useRef<HTMLDivElement>(null)
  const inputRef = React.useRef<HTMLInputElement | null>(null)
  const buttonRef = React.useRef<HTMLButtonElement>(null)
  const popoverRef = React.useRef<HTMLDivElement>(null)
  const ref = useMergedRef(inputRef, forwardedRef)

  const locale = useLocale(localeProp)
  const text = React.useMemo(
    () => createDateText({ locale, format, formatDate, showTime }),
    [locale, format, formatDate, showTime],
  )
  const words = { ...DEFAULT_DATE_PICKER_LABELS, ...labels }
  const context = { today: today ?? new Date(), value, minDate, maxDate }

  /** What is being typed; null while the field shows the value. */
  const [typed, setTyped] = React.useState<string | null>(null)
  const [rejected, setRejected] = React.useState<DatePickerInvalidReason | null>(null)
  /** What is being typed for the time, or was and is none; null while its field shows the time of the value. */
  const [typedTime, setTypedTime] = React.useState<string | null>(null)
  /** Whether it is that time which was rejected. */
  const [isTimeRejected, setIsTimeRejected] = React.useState(false)
  const written = value ? text.format(value) : ''
  const entry = typed === null ? undefined : text.parse(typed, context)
  /** The date the calendar marks: it follows what is typed. */
  const shownDate = entry ? (entry.status === 'valid' ? entry.date : undefined) : value

  /** The day that a time alone belongs to. */
  const timeDay = value ?? clampToRange(context.today, minDate, maxDate)
  /** What the field says. A time that is none stands in it as typed, so it also says so with the calendar closed. */
  const shownText = isTimeRejected && typedTime !== null ? text.withTypedTime(timeDay, typedTime) : (typed ?? written)

  const showValue = () => {
    setTyped(null)
    setRejected(null)
    setIsTimeRejected(false)
    if (isTimeRejected) setTypedTime(null)
  }
  const time = value?.getTime()
  React.useEffect(showValue, [time])
  useFormReset(inputRef, showValue)

  /* ─── Calendar ─────────────────────────────────────────────────── */

  const [open, setOpen] = React.useState(false)
  const [month, setMonth] = React.useState<Date>()
  const canChange = !disabled && !readOnly
  /** How the pointer was pressed that a click ends, and whether a finger opened the calendar. */
  const pressRef = React.useRef<string | undefined>(undefined)
  const isByTouchRef = React.useRef(false)

  const openCalendar = (focus: 'field' | 'days', isByTouch = false) => {
    if (!open) {
      isByTouchRef.current = isByTouch
      // Now, as the focus goes into it.
      flushSync(() => {
        setMonth(clampToRange(shownDate ?? context.today, minDate, maxDate))
        setOpen(true)
      })
    }
    if (focus === 'field') inputRef.current?.focus({ preventScroll: true })
    else if (popoverRef.current) focusDays(popoverRef.current)
  }

  const closeCalendar = () => {
    // The field would bring up the keyboard of a phone.
    const target = isByTouchRef.current ? buttonRef.current : inputRef.current
    target?.focus({ preventScroll: true })
    setOpen(false)
  }

  useIsomorphicLayoutEffect(() => {
    if (!open || !popoverRef.current || !inputRef.current || !rootRef.current) return
    return holdBesideField(popoverRef.current, inputRef.current, rootRef.current)
  }, [open])

  React.useEffect(() => {
    if (!open) return
    return onPressOutside(rootRef.current, () => {
      // The browser moves the focus on to what was pressed.
      if (popoverRef.current?.contains(document.activeElement)) closeCalendar()
      else setOpen(false)
    })
  }, [open])

  /* ─── Value ────────────────────────────────────────────────────── */

  const choose = (date: Date) => {
    showValue()
    setMonth(date)
    if (toDateFieldValue(date, showTime) !== toDateFieldValue(value, showTime)) onChange(date)
  }

  const chooseDay = (day: Date) => {
    choose(showTime ? withTimeOf(day, value) : day)
    // The time is still to come.
    if (!showTime) closeCalendar()
  }

  /** Takes what was typed; false when it was rejected. */
  const commit = (): boolean => {
    if (!entry) return true
    if (entry.status === 'invalid') {
      setRejected(entry.reason)
      return false
    }
    if (entry.status === 'valid') choose(entry.date)
    else {
      showValue()
      if (value) onClear()
    }
    return true
  }

  const handleChange = (event: React.ChangeEvent<HTMLInputElement>) => {
    const next = event.target.value
    showValue()
    setTyped(next)
    const result = text.parse(next, context)
    if (result.status !== 'valid') return
    setMonth(result.date)
    if (text.isWhole(next, result.date)) choose(result.date)
  }

  const commitTime = () => {
    if (typedTime === null || isTimeRejected) return
    const minutes = text.time.parse(typedTime)
    if (minutes !== null) choose(withMinutes(timeDay, minutes))
    if (minutes === null && typedTime.trim()) {
      setTyped(null)
      setRejected('unparseable')
      setIsTimeRejected(true)
    } else setTypedTime(null)
  }

  const handleBlur = (event: React.FocusEvent) => {
    if (rootRef.current?.contains(event.relatedTarget)) return
    // The window went to the back, and the focus will be here again.
    if (document.activeElement === event.target) return
    if (canChange) commit()
  }

  const handleKeyDown = (event: React.KeyboardEvent<HTMLInputElement>) => {
    onKeyDown?.(event)
    if (event.defaultPrevented || event.nativeEvent.isComposing || !canChange) return
    if (event.key === 'ArrowDown') {
      event.preventDefault()
      openCalendar('days')
    } else if (event.key === 'Tab') {
      setOpen(false)
    } else if (event.key === 'Escape' && (open || typed !== null || rejected)) {
      event.preventDefault()
      if (open) setOpen(false)
      else showValue()
    } else if (event.key === 'Enter') {
      // Only an Enter that has nothing to do here sends the form.
      if (open || shownText !== written) event.preventDefault()
      commit()
      setOpen(false)
    }
  }

  const handlePopoverKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
    if (event.defaultPrevented) return
    if (event.key === 'Escape') {
      // One press closes one thing: not also the dialog this stands in.
      event.preventDefault()
      closeCalendar()
    } else if (event.key === 'Tab') {
      keepTabInside(event, event.currentTarget)
    }
  }

  /* ─── What was rejected ────────────────────────────────────────── */

  const isOutOfRange = value !== undefined && isDateOutOfRange(value, minDate, maxDate)
  const reason = rejected ?? (isOutOfRange ? 'out-of-range' : null)
  const hint = reason ? text.invalidMessage(reason, context) : ''
  const message = rejected && (typeof invalidMessage === 'function' ? invalidMessage(rejected) : (invalidMessage ?? hint))
  // A form is not sent with it, as with a date field of the browser.
  const validity = message || hint
  React.useEffect(() => inputRef.current?.setCustomValidity(validity), [validity])
  const toldRef = React.useRef(rejected)
  React.useEffect(() => {
    if (toldRef.current === rejected) return
    toldRef.current = rejected
    onInvalidChange?.(rejected)
  }, [rejected, onInvalidChange])

  const takePress = () => {
    const press = pressRef.current
    pressRef.current = undefined
    return press
  }

  return (
    <div ref={rootRef} className={cn(datePickerRootStyles, className)} style={style} onBlur={handleBlur}>
      <input
        ref={ref}
        id={inputId}
        type="text"
        role="combobox"
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls={open ? popoverId : undefined}
        autoComplete="off"
        spellCheck={false}
        placeholder={placeholder ?? text.placeholder}
        disabled={disabled}
        readOnly={readOnly}
        {...props}
        aria-invalid={rejected ? true : isMarkedInvalid}
        aria-describedby={cn(describedBy, message && messageId) || undefined}
        className={datePickerFieldStyles}
        data-empty={shownText ? undefined : ''}
        data-readonly={readOnly ? '' : undefined}
        value={shownText}
        onChange={handleChange}
        onKeyDown={handleKeyDown}
        onPointerDown={(event) => {
          pressRef.current = event.pointerType
          onPointerDown?.(event)
        }}
        onMouseDown={(event) => {
          onMouseDown?.(event)
          // A finger that opens the calendar leaves the keyboard of the phone away; the next one can type.
          if (pressRef.current === 'touch' && canChange && !open) event.preventDefault()
        }}
        onClick={(event) => {
          onClick?.(event)
          const press = takePress()
          if (!event.defaultPrevented && canChange && !open) openCalendar(press === 'touch' ? 'days' : 'field', press === 'touch')
        }}
      />
      <button
        ref={buttonRef}
        type="button"
        // The arrow keys of the field do the same.
        tabIndex={-1}
        aria-label={words.chooseDate}
        aria-haspopup="dialog"
        aria-expanded={open}
        disabled={!canChange}
        className={datePickerButtonStyles}
        onPointerDown={(event) => {
          pressRef.current = event.pointerType
        }}
        // The focus stays where it is.
        onMouseDown={(event) => event.preventDefault()}
        onClick={() => {
          const press = takePress()
          if (open) closeCalendar()
          else openCalendar(press === 'mouse' ? 'field' : 'days', press === 'touch')
        }}
      >
        <CalendarIcon />
      </button>
      {name !== undefined && (
        <input type="hidden" name={name} form={props.form} disabled={disabled} value={rejected ? '' : toDateFieldValue(value, showTime)} />
      )}
      <p id={messageId} aria-live="polite" className={message ? datePickerMessageStyles : undefined}>
        {message}
      </p>
      {open && (
        <div
          ref={popoverRef}
          id={popoverId}
          role="dialog"
          aria-label={words.chooseDate}
          tabIndex={-1}
          className={datePickerDropdownStyles}
          onKeyDown={handlePopoverKeyDown}
          // The focus stays in the field for a pointer, which can type on.
          onMouseDown={(event) => {
            if (!(event.target instanceof HTMLInputElement)) event.preventDefault()
          }}
        >
          <DatePresets
            className={datePickerPopoverPresetsStyles}
            inputId={inputId}
            value={value}
            presets={presets}
            presetsLabel={presetsLabel}
            today={today}
            minDate={minDate}
            maxDate={maxDate}
            showTime={showTime}
            onChoose={chooseDay}
          />
          <Calendar
            className={datePickerCalendarStyles}
            value={shownDate}
            month={month}
            onMonthChange={setMonth}
            onSelect={chooseDay}
            minDate={minDate}
            maxDate={maxDate}
            today={today}
            locale={locale}
            weekStartsOn={weekStartsOn ?? resolveWeekStart(locale)}
            labels={words}
          />
          {showTime && (
            <TimeField
              value={value}
              typed={typedTime}
              time={text.time}
              label={words.time}
              messageId={isTimeRejected ? messageId : undefined}
              onType={(next) => {
                if (isTimeRejected) showValue()
                setTypedTime(next)
              }}
              onCommit={commitTime}
              onStep={(minutes) => {
                setTypedTime(null)
                choose(withMinutes(timeDay, minutes))
              }}
              onDone={closeCalendar}
            />
          )}
        </div>
      )}
    </div>
  )
})

function CalendarIcon() {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M8 2v4M16 2v4M3 10h18" />
      <rect x="3" y="4" width="18" height="18" rx="2" />
    </svg>
  )
}
