import { nextChoice } from '@refraction-ui/shared'

/** A single day chip shown in the day-selector row. */
export type SlotDay = {
  /** Unique identifier for the day (e.g. "2024-06-14"). */
  id: string
  /** Short weekday label (e.g. "Fri"). */
  weekday: string
  /** Day-of-month label (e.g. "14" or 14). */
  dayNum: string | number
}

/** The currently-selected day + time slot pair. */
export type SlotSelection = {
  /** The `id` of the selected day. */
  dayId: string
  /** The selected time slot string (e.g. "10:00 AM"). */
  slot: string
}

/** The picker's own words, for a page in another language. */
export interface SlotPickerLabels {
  /** The heading of the days, and their name for a screen reader. */
  day: string
  /** The heading of the times, and their name for a screen reader. */
  time: string
  /** Stands in place of the times on a day that has none. */
  empty: string
}

export const SLOT_PICKER_DEFAULT_LABELS: SlotPickerLabels = {
  day: 'Pick a day',
  time: 'Pick a time',
  empty: 'No times on this day.',
}

/**
 * Return the list of available time slots for a given day.
 * Returns an empty array when `dayId` has no entry in `slotsByDay`.
 */
export function slotsForDay(
  slotsByDay: Record<string, string[]>,
  dayId: string,
): string[] {
  return slotsByDay[dayId] ?? []
}

/**
 * Check whether a specific slot in a specific day is currently selected.
 */
export function isSlotSelected(
  value: SlotSelection | undefined,
  dayId: string,
  slot: string,
): boolean {
  return value?.dayId === dayId && value?.slot === slot
}

export interface SlotPickerAPI {
  /** ARIA attributes to spread on the root group element. */
  ariaProps: { role: 'group'; 'aria-label': string }
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/** The part of a `keydown` that {@link moveSlotChoice} reads, of React or of the browser. */
export interface SlotKeyEvent {
  key: string
  target: EventTarget | null
  altKey: boolean
  ctrlKey: boolean
  metaKey: boolean
  preventDefault(): void
}

/**
 * Chooses the next day or time in `group` with the arrow keys, and the first
 * or the last with Home and End, past what is taken. An arrow moves the way it
 * points, also in right-to-left text.
 */
export function moveSlotChoice(event: SlotKeyEvent, group: HTMLElement): void {
  if (event.altKey || event.ctrlKey || event.metaKey) return
  const radios = [...group.querySelectorAll<HTMLButtonElement>('[role="radio"]:enabled')]
  const from = radios.indexOf(event.target as HTMLButtonElement)
  if (from === -1) return
  const to = nextChoice(event.key, from, radios.length, { rtl: getComputedStyle(group).direction === 'rtl' })
  if (to === undefined) return
  event.preventDefault()
  if (to === from) return
  radios[to].focus()
  radios[to].click()
}

/**
 * Build the framework-agnostic root props for a slot picker.
 *
 * Returns `role="group"` with an accessible label and data attributes.
 * Adapters spread these onto their container element.
 */
export function createSlotPicker(labels: Partial<SlotPickerLabels> = {}): SlotPickerAPI {
  return {
    ariaProps: {
      role: 'group',
      'aria-label': labels.time ?? SLOT_PICKER_DEFAULT_LABELS.time,
    },
    dataAttributes: {
      'data-component': 'slot-picker',
    },
  }
}
