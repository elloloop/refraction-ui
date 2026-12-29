import * as React from 'react'
import {
  createOtpInput,
  getTypedCharacter,
  otpInputContainerVariants,
  otpInputSlotVariants,
  type OtpInputType,
} from '@refraction-ui/otp-input'
import { cn } from '@refraction-ui/shared'

/** A device whose main pointer is a finger, and which types on a keyboard on the screen. */
const TOUCH_POINTER = '(pointer: coarse)'

export interface OtpInputProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onChange'> {
  length?: number
  value?: string
  onChange?: (value: string) => void
  /** Called with the code when every box is filled. */
  onComplete?: (value: string) => void
  autoFocus?: boolean
  type?: OtpInputType
  disabled?: boolean
  size?: 'sm' | 'default' | 'lg'
}

/**
 * OtpInput -- a row of individual input boxes for one-time password entry.
 *
 * Features: auto-advance on type, backspace navigation, numeric/text mode. A code that
 * is pasted, or that the browser fills in from a message, goes into every box, and
 * `onComplete` says when the last one is filled.
 * `aria-invalid` marks every box, for a code that was not accepted. `focus()` on its
 * ref goes to the box to type in next: the first empty one, or the last.
 */
export const OtpInput = React.forwardRef<HTMLDivElement, OtpInputProps>(
  function OtpInput({
    length = 6,
    value = '',
    onChange,
    onComplete,
    autoFocus = false,
    type = 'number',
    disabled = false,
    size = 'default',
    className,
    'aria-invalid': ariaInvalid,
    ...props
  }, ref) {
    const invalid = ariaInvalid !== undefined && ariaInvalid !== false && ariaInvalid !== 'false'
    const inputRefs = React.useRef<(HTMLInputElement | null)[]>([])
    const rootRef = React.useRef<HTMLDivElement>(null)
    // The focus was asked for, and nothing was typed since.
    const asked = React.useRef(false)
    const focusNext = (options?: FocusOptions) => {
      const boxes = inputRefs.current.filter((box) => box !== null)
      const next = boxes.find((box) => box.value === '') ?? boxes.at(-1)
      next?.focus(options)
    }
    // A row of boxes takes no focus of its own, so asking it to is asking for a box.
    React.useImperativeHandle(ref, () =>
      Object.assign(rootRef.current as HTMLDivElement, {
        focus: (options?: FocusOptions) => {
          asked.current = true
          focusNext(options)
        },
      }),
    )
    const [focusedIndex, setFocusedIndex] = React.useState(autoFocus ? 0 : -1)
    const [values, setValues] = React.useState<string[]>(() =>
      Array.from({ length }, (_, i) => value.charAt(i) || ''),
    )

    // Sync external value changes. A value that only hands back what was typed
    // moves nothing: a character stays in its box when one before it is empty.
    React.useEffect(() => {
      setValues((held) =>
        held.length === length && held.join('') === value
          ? held
          : Array.from({ length }, (_, i) => value.charAt(i) || ''),
      )
    }, [value, length])

    // A code cleared together with focus() leaves its boxes only now.
    React.useEffect(() => {
      if (asked.current && rootRef.current?.contains(document.activeElement)) focusNext()
    }, [values])

    // Auto-focus first input
    React.useEffect(() => {
      if (autoFocus && inputRefs.current[0]) {
        inputRefs.current[0].focus()
      }
    }, [autoFocus])

    // The browser fills a code into the first box, which spreads it. Until that
    // works, on a page from the server, it takes one character like the others.
    const [spreads, setSpreads] = React.useState(false)
    React.useEffect(() => setSpreads(true), [])

    const api = createOtpInput({ length, value, autoFocus, type, disabled })

    /** Takes over what is in the boxes now, and tells the parent. */
    const change = (next: string[]) => {
      asked.current = false
      setValues(next)
      const code = next.join('')
      onChange?.(code)
      if (!next.includes('')) onComplete?.(code)
    }

    const updateValue = (index: number, char: string) => {
      const filtered = type === 'number' ? char.replace(/[^0-9]/g, '') : char
      const newChar = filtered.charAt(0) || ''
      const newValues = [...values]
      newValues[index] = newChar
      change(newValues)
      return newChar
    }

    /** Puts a whole code into the boxes. */
    const spread = (code: string) => {
      const parsed = api.parsePaste(code)
      // A text that holds nothing for the boxes leaves them as they are.
      if (parsed.every((char) => char === '')) return
      change(parsed)

      // Focus the last filled input or the next empty one
      let lastFilledIndex = -1
      for (let i = parsed.length - 1; i >= 0; i--) {
        if (parsed[i] !== '') { lastFilledIndex = i; break }
      }
      const nextIndex = Math.min(lastFilledIndex + 1, length - 1)
      setFocusedIndex(nextIndex)
      inputRefs.current[nextIndex]?.focus()
      if (!parsed.includes('')) finish(nextIndex)
    }

    const handleInput = (index: number, e: React.ChangeEvent<HTMLInputElement>) => {
      const char = getTypedCharacter(e.target.value, values[index])
      if (char === undefined) {
        spread(e.target.value)
        return
      }
      // A letter typed over a digit is refused, and the digit stays.
      if (char && type === 'number' && !/[0-9]/.test(char) && values[index]) return
      // A space is no part of a code, in either type.
      if (/\s/.test(char)) return
      const result = updateValue(index, char)

      // Auto-advance to next input
      if (result && index < length - 1) {
        setFocusedIndex(index + 1)
        inputRefs.current[index + 1]?.focus()
      } else if (result) {
        finish(index)
      }
    }

    /** The last box is filled. The keyboard of a phone has no more to do there. */
    const finish = (index: number) => {
      if (window.matchMedia?.(TOUCH_POINTER).matches) inputRefs.current[index]?.blur()
    }

    const handleKeyDown = (index: number, e: React.KeyboardEvent<HTMLInputElement>) => {
      if (e.key === 'Backspace') {
        e.preventDefault()
        if (values[index]) {
          updateValue(index, '')
        } else if (index > 0) {
          updateValue(index - 1, '')
          setFocusedIndex(index - 1)
          inputRefs.current[index - 1]?.focus()
        }
      }

      // The same character typed over itself changes nothing, but moves on too.
      if (e.key === values[index] && index < length - 1 && !e.ctrlKey && !e.metaKey && !e.altKey) {
        e.preventDefault()
        inputRefs.current[index + 1]?.focus()
      }

      if (e.key === 'ArrowLeft' && index > 0) {
        e.preventDefault()
        setFocusedIndex(index - 1)
        inputRefs.current[index - 1]?.focus()
      }

      if (e.key === 'ArrowRight' && index < length - 1) {
        e.preventDefault()
        setFocusedIndex(index + 1)
        inputRefs.current[index + 1]?.focus()
      }
    }

    const handlePaste = (e: React.ClipboardEvent<HTMLInputElement>) => {
      e.preventDefault()
      spread(e.clipboardData.getData('text'))
    }

    const handleFocus = (index: number) => {
      setFocusedIndex(index)
      inputRefs.current[index]?.select()
    }

    const handleBlur = () => {
      setFocusedIndex(-1)
    }

    return (
      <div
        ref={rootRef}
        className={cn(otpInputContainerVariants({ size }), className)}
        {...api.rootAriaProps}
        {...props}
      >
        {Array.from({ length }, (_, index) => {
          const isFocused = index === focusedIndex
          const isFilled = values[index] !== ''

          return (
            <input
              key={index}
              ref={(el) => { inputRefs.current[index] = el }}
              className={cn(otpInputSlotVariants({
                size,
                focused: isFocused ? 'true' : 'false',
                filled: isFilled ? 'true' : 'false',
                invalid: invalid ? 'true' : 'false',
              }))}
              value={values[index]}
              onChange={(e) => handleInput(index, e)}
              onKeyDown={(e) => handleKeyDown(index, e)}
              onPaste={handlePaste}
              onFocus={() => handleFocus(index)}
              // A press puts the caret beside the character after the focus came.
              onClick={(e) => e.currentTarget.select()}
              onBlur={handleBlur}
              maxLength={index === 0 && spreads ? undefined : 1}
              inputMode={type === 'number' ? 'numeric' : 'text'}
              pattern={type === 'number' ? '[0-9]*' : undefined}
              autoComplete={index === 0 ? 'one-time-code' : 'off'}
              disabled={disabled}
              {...api.getSlotProps(index).ariaProps}
              aria-invalid={ariaInvalid}
              data-slot="otp-slot"
              data-focused={isFocused ? '' : undefined}
              data-filled={isFilled ? '' : undefined}
            />
          )
        })}
      </div>
    )
  },
)
