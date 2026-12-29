import { createOtpInput, getTypedCharacter, otpInputSlotVariants } from '@refraction-ui/otp-input'

type OtpInputSize = 'sm' | 'default' | 'lg'

/** A device whose main pointer is a finger, and which types on a keyboard on the screen. */
const TOUCH_POINTER = '(pointer: coarse)'

/** Sets up every row of boxes below `scope` that is not set up yet. */
export function initOtpInputs(scope: ParentNode = document) {
  scope.querySelectorAll<HTMLElement>('[data-rfr-otp]:not([data-rfr-otp-init])').forEach(setUpOtpInput)
}

function setUpOtpInput(root: HTMLElement) {
  root.setAttribute('data-rfr-otp-init', '')
  const slots = [...root.querySelectorAll<HTMLInputElement>('[data-rfr-otp-slot]')]
  if (slots.length === 0 || root.getAttribute('data-rfr-otp-disabled') === 'true') return

  const length = slots.length
  const type = root.getAttribute('data-rfr-otp-type') === 'text' ? 'text' : 'number'
  const size = (root.getAttribute('data-rfr-otp-size') || 'default') as OtpInputSize
  const hiddenInput = root.querySelector<HTMLInputElement>('[data-rfr-otp-hidden]')
  const { parsePaste } = createOtpInput({ length, type })

  /** What the boxes held after the last change. */
  let held = slots.map((slot) => slot.value)

  function updateSlotClasses(slot: HTMLInputElement, focused = slot === document.activeElement) {
    const filled = slot.value !== ''
    const invalid = slot.getAttribute('aria-invalid')
    slot.toggleAttribute('data-filled', filled)
    slot.className = otpInputSlotVariants({
      size,
      focused: focused ? 'true' : 'false',
      filled: filled ? 'true' : 'false',
      invalid: invalid && invalid !== 'false' ? 'true' : 'false',
    })
  }

  function report() {
    held = slots.map((slot) => slot.value)
    const value = held.join('')
    // What a form sends.
    if (hiddenInput) hiddenInput.value = value
    root.dispatchEvent(new CustomEvent('rfr-otp-change', { detail: { value }, bubbles: true }))
    if (!held.includes('')) {
      root.dispatchEvent(new CustomEvent('rfr-otp-complete', { detail: { value }, bubbles: true }))
    }
  }

  function setCharacter(index: number, char: string) {
    slots[index].value = char
    updateSlotClasses(slots[index])
    report()
  }

  /** The last box is filled. The keyboard of a phone has no more to do there. */
  function finish(slot: HTMLInputElement) {
    if (window.matchMedia?.(TOUCH_POINTER).matches) slot.blur()
  }

  /** Puts a whole code into the boxes, and the focus on the next empty one or the last. */
  function spread(code: string) {
    const values = parsePaste(code)
    // A text that holds nothing for the boxes leaves them as they are.
    if (values.every((char) => char === '')) {
      slots.forEach((slot, i) => {
        slot.value = held[i]
      })
      return
    }
    slots.forEach((slot, i) => {
      slot.value = values[i]
      updateSlotClasses(slot)
    })
    report()
    const next = slots[Math.min(values.join('').length, length - 1)]
    next.focus()
    if (!values.includes('')) finish(next)
  }

  slots.forEach((slot, index) => {
    // A letter typed over a digit is refused, and the digit stays.
    slot.addEventListener('beforeinput', (e) => {
      if (type === 'number' && e.data && !/[0-9]/.test(e.data)) e.preventDefault()
    })

    slot.addEventListener('input', () => {
      const typed = getTypedCharacter(slot.value, held[index])
      if (typed === undefined) {
        spread(slot.value)
        return
      }
      // A space is no part of a code, in either type.
      if (/\s/.test(typed)) {
        slot.value = held[index]
        return
      }
      const char = type === 'number' ? typed.replace(/[^0-9]/g, '') : typed
      setCharacter(index, char)
      if (!char) return
      if (index < length - 1) slots[index + 1].focus()
      else finish(slot)
    })

    slot.addEventListener('keydown', (e) => {
      if (e.key === 'Backspace') {
        e.preventDefault()
        if (slot.value) {
          setCharacter(index, '')
        } else if (index > 0) {
          slots[index - 1].focus()
          setCharacter(index - 1, '')
        }
      }

      // The same character typed over itself changes nothing, but moves on too.
      if (e.key === slot.value && index < length - 1 && !e.ctrlKey && !e.metaKey && !e.altKey) {
        e.preventDefault()
        slots[index + 1].focus()
      }

      if (e.key === 'ArrowLeft' && index > 0) {
        e.preventDefault()
        slots[index - 1].focus()
      }

      if (e.key === 'ArrowRight' && index < length - 1) {
        e.preventDefault()
        slots[index + 1].focus()
      }
    })

    slot.addEventListener('paste', (e) => {
      e.preventDefault()
      spread(e.clipboardData?.getData('text') ?? '')
    })

    slot.addEventListener('focus', () => {
      updateSlotClasses(slot, true)
      slot.setAttribute('data-focused', '')
      slot.select()
    })

    // A press puts the caret beside the character after the focus came.
    slot.addEventListener('click', () => slot.select())

    slot.addEventListener('blur', () => {
      updateSlotClasses(slot, false)
      slot.removeAttribute('data-focused')
    })
  })

  if (root.getAttribute('data-rfr-otp-autofocus') === 'true') slots[0].focus()
}
