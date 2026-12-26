import { fromDateFieldValue, isDateOutOfRange, toDateFieldValue, withTimeOf } from '@refraction-ui/date-picker'
import { dispatchDateChange } from './date-change-event.js'
import { setUpDateField } from './date-field-client.js'
import { dayOfPreset } from './date-presets-client.js'

export { DATE_CHANGE_EVENT } from './date-change-event.js'

const INIT = 'data-rfr-datepicker-init'

/**
 * The value a preset would give the input today, or undefined when it cannot
 * be chosen: the input is disabled or read-only, or the day is out of range.
 */
function presetValue(button: HTMLButtonElement, input: HTMLInputElement): string | undefined {
  if (input.disabled || input.readOnly) return undefined
  const day = dayOfPreset(button)
  if (isDateOutOfRange(day, fromDateFieldValue(input.min), fromDateFieldValue(input.max))) return undefined
  const withTime = input.type === 'datetime-local'
  return toDateFieldValue(withTime ? withTimeOf(day, fromDateFieldValue(input.value)) : day, withTime)
}

function setUpInput(input: HTMLInputElement): void {
  // An empty date is shown like a placeholder.
  const markEmpty = () => input.toggleAttribute('data-empty', !input.value)
  markEmpty()
  input.addEventListener('input', markEmpty)
  input.addEventListener('change', () => {
    markEmpty()
    if (input.value) dispatchDateChange(input, input.value)
  })
}

function setUpPreset(button: HTMLButtonElement): void {
  const inputId = button.getAttribute('aria-controls')
  const input = inputId ? button.ownerDocument.getElementById(inputId) : null
  if (!(input instanceof HTMLInputElement)) {
    console.warn(`[refraction-ui] Date preset "${button.dataset.rfrDatepickerPreset}" has no input to fill.`)
    button.disabled = true
    return
  }
  // The server cannot know the reader's date, so the range is checked here.
  button.disabled = presetValue(button, input) === undefined
  button.addEventListener('click', () => {
    // Resolve again when chosen: a page left open past midnight must not
    // pick yesterday's "Tomorrow".
    const value = presetValue(button, input)
    if (value === undefined) {
      button.disabled = true
      return
    }
    input.value = value
    input.dispatchEvent(new Event('input', { bubbles: true }))
    input.dispatchEvent(new Event('change', { bubbles: true }))
  })
}

/** Wire every date picker and preset under `root` that is not wired yet. */
export function initDatePickers(root: ParentNode = document): void {
  const setUpNew = <T extends HTMLElement>(selector: string, setUp: (element: T) => void) => {
    for (const element of root.querySelectorAll<T>(`${selector}:not([${INIT}])`)) {
      element.setAttribute(INIT, '')
      setUp(element)
    }
  }
  setUpNew<HTMLElement>('div[data-rfr-datepicker]', setUpDateField)
  // With `native`, the input is the whole field and its presets stand under it.
  setUpNew<HTMLInputElement>('input[data-rfr-datepicker]', setUpInput)
  setUpNew<HTMLButtonElement>('button[data-rfr-datepicker-preset]:not(div[data-rfr-datepicker] *)', setUpPreset)
}
