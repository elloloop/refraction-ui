import * as React from 'react'
import {
  createSlotPicker,
  slotsForDay,
  isSlotSelected,
  moveSlotChoice,
  SLOT_PICKER_DEFAULT_LABELS,
  slotPickerVariants,
  slotPickerDayRowClass,
  slotPickerDayVariants,
  slotPickerWeekdayVariants,
  slotPickerDayNumberClass,
  slotPickerGridClass,
  slotPickerSlotVariants,
  slotPickerSectionLabelClass,
  slotPickerTimezoneClass,
  slotPickerEmptyClass,
  type SlotDay,
  type SlotSelection,
  type SlotPickerLabels,
} from '@refraction-ui/slot-picker'
import { cn } from '@refraction-ui/shared'

export type { SlotDay, SlotSelection, SlotPickerLabels }

export interface SlotPickerProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect' | 'results' | 'color' | 'content' | 'defaultValue' | 'onChange'> {
  /** The list of days to show as chips. */
  days: SlotDay[]
  /** Map of dayId → available time slot strings. */
  slotsByDay: Record<string, string[]>
  /** Controlled selection value. */
  value?: SlotSelection
  /** Initial selection for uncontrolled usage. */
  defaultValue?: SlotSelection
  /** Called when the user picks a day + slot. */
  onChange?: (selection: SlotSelection) => void
  /** The day whose times show, when your page holds it. Without it the picker does. */
  selectedDayId?: string
  /** The day whose times show at first. Without it that of the selection. */
  defaultSelectedDayId?: string
  /** Called when another day is picked, before there is a time on it. Load its times here. */
  onDaySelected?: (dayId: string) => void
  /** Label shown beside the "Pick a time" heading (e.g. "Eastern Time"). */
  timezoneLabel?: string
  /** Slot strings that should be rendered as disabled. */
  disabledSlots?: string[]
  /** The picker's own words, for a page in another language. */
  labels?: Partial<SlotPickerLabels>
}

/**
 * SlotPicker — for booking: a day, then one of the times that are free on it.
 *
 * Renders a row of day chips (radiogroup) and a grid of time-slot buttons
 * (radiogroup) for the currently-selected day. Supports controlled (`value`)
 * and uncontrolled (`defaultValue`) usage. Picking a day shows its times and
 * calls `onDaySelected`; `onChange` is called once there is a time as well, which is at once when the
 * chosen time is free on the new day too.
 */
export const SlotPicker = React.forwardRef<HTMLDivElement, SlotPickerProps>(
  function SlotPicker(
    {
      days,
      slotsByDay,
      value: valueProp,
      defaultValue,
      onChange,
      selectedDayId: selectedDayIdProp,
      defaultSelectedDayId,
      onDaySelected,
      timezoneLabel,
      disabledSlots = [],
      labels,
      className,
      ...props
    },
    ref,
  ) {
    const isControlled = valueProp !== undefined
    const [internal, setInternal] = React.useState<SlotSelection | undefined>(
      defaultValue,
    )
    const value = isControlled ? valueProp : internal

    // The day whose times are shown. Without a time it is no selection yet, so
    // it is held here until the selection changes.
    const selection = value && `${value.dayId} ${value.slot}`
    const [opened, setOpened] = React.useState<{ dayId: string; selection?: string } | undefined>(
      defaultSelectedDayId === undefined ? undefined : { dayId: defaultSelectedDayId, selection },
    )
    const selectedDayId =
      selectedDayIdProp ?? (opened && opened.selection === selection ? opened.dayId : value?.dayId)

    const select = (next: SlotSelection) => {
      if (!isControlled) setInternal(next)
      onChange?.(next)
    }

    const handleDaySelect = (dayId: string) => {
      setOpened({ dayId, selection })
      if (dayId !== selectedDayId) onDaySelected?.(dayId)
      // Keep the slot only if it's still available on the new day.
      const slot = value?.slot
      if (slot && slotsForDay(slotsByDay, dayId).includes(slot) && !disabledSlots.includes(slot)) {
        select({ dayId, slot })
      }
    }

    const api = createSlotPicker(labels)
    const words = { ...SLOT_PICKER_DEFAULT_LABELS, ...labels }
    const handleKeyDown = (event: React.KeyboardEvent<HTMLElement>) => moveSlotChoice(event, event.currentTarget)
    const currentSlots = selectedDayId ? slotsForDay(slotsByDay, selectedDayId) : []
    const freeSlots = currentSlots.filter((slot) => !disabledSlots.includes(slot))

    // Tab reaches the chosen one of a group, or its first when none is chosen.
    const dayStop = days.some((day) => day.id === selectedDayId) ? selectedDayId : days[0]?.id
    const slotStop =
      freeSlots.find((slot) => selectedDayId && isSlotSelected(value, selectedDayId, slot)) ?? freeSlots[0]

    return (
      <div
        ref={ref}
        className={cn(slotPickerVariants(), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {/* Day row */}
        <div>
          <p className={slotPickerSectionLabelClass}>{words.day}</p>
          <div role="radiogroup" aria-label={words.day} className={slotPickerDayRowClass} onKeyDown={handleKeyDown}>
            {days.map((day) => {
              const isSelected = selectedDayId === day.id
              const selected = isSelected ? 'true' : 'false'
              return (
                <button
                  key={day.id}
                  type="button"
                  role="radio"
                  aria-checked={isSelected}
                  tabIndex={day.id === dayStop ? 0 : -1}
                  data-state={isSelected ? 'checked' : 'unchecked'}
                  className={slotPickerDayVariants({ selected })}
                  onClick={() => handleDaySelect(day.id)}
                >
                  <span className={slotPickerWeekdayVariants({ selected })}>{day.weekday}</span>
                  <span className={slotPickerDayNumberClass}>{day.dayNum}</span>
                </button>
              )
            })}
          </div>
        </div>

        {/* Slot grid */}
        {selectedDayId && (
          <div>
            <p className={slotPickerSectionLabelClass}>
              {words.time}
              {timezoneLabel && (
                <span className={slotPickerTimezoneClass}>{timezoneLabel}</span>
              )}
            </p>
            {currentSlots.length === 0 ? (
              <p className={slotPickerEmptyClass}>{words.empty}</p>
            ) : (
              <div role="radiogroup" aria-label={words.time} className={slotPickerGridClass} onKeyDown={handleKeyDown}>
                {currentSlots.map((slot) => {
                  const isSelected = isSlotSelected(value, selectedDayId, slot)
                  const isDisabled = disabledSlots.includes(slot)
                  return (
                    <button
                      key={slot}
                      type="button"
                      role="radio"
                      aria-checked={isSelected}
                      aria-disabled={isDisabled || undefined}
                      disabled={isDisabled}
                      tabIndex={slot === slotStop ? 0 : -1}
                      data-state={isSelected ? 'checked' : 'unchecked'}
                      className={slotPickerSlotVariants({
                        selected: isSelected ? 'true' : 'false',
                        disabled: isDisabled ? 'true' : 'false',
                      })}
                      onClick={() => select({ dayId: selectedDayId, slot })}
                    >
                      {slot}
                    </button>
                  )
                })}
              </div>
            )}
          </div>
        )}
      </div>
    )
  },
)
