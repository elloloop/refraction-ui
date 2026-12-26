import type { DatePickerInvalidReason } from '@refraction-ui/date-picker'

/** Dispatched from the input, bubbling, whenever it gets a new value. */
export const DATE_CHANGE_EVENT = 'rfr-date-change'

/** Reports a new date, given as `YYYY-MM-DD` or `YYYY-MM-DDTHH:mm`. */
export function dispatchDateChange(input: HTMLInputElement, value: string): void {
  const date = new Date(value)
  input.dispatchEvent(new CustomEvent(DATE_CHANGE_EVENT, { detail: { date, iso: date.toISOString() }, bubbles: true }))
}

/**
 * Dispatched from the input, bubbling, when what was typed is rejected, and
 * when that is over. The date before it is still the value: hold a save back.
 */
export const DATE_INVALID_EVENT = 'rfr-date-invalid'

/** Reports why what was typed is rejected, or null once it is not. */
export function dispatchDateInvalid(input: HTMLInputElement, reason: DatePickerInvalidReason | null): void {
  input.dispatchEvent(new CustomEvent(DATE_INVALID_EVENT, { detail: { reason }, bubbles: true }))
}
