import * as React from 'react'
import {
  createInput,
  inputIconVariants,
  inputLeadingIconPadding,
  inputTrailingIconPadding,
  inputTrailingIconsPadding,
  inputVariants,
  type InputValidationState,
} from '@refraction-ui/input'
import { cn } from '@refraction-ui/shared'

export interface InputProps extends Omit<React.InputHTMLAttributes<HTMLInputElement>, 'size'> {
  /**
   * Visual size of the input.
   *
   * Note: this prop intentionally **shadows** the native HTML `size`
   * attribute (which would otherwise control the visible character width
   * of the `<input>` element). We re-purpose the name for our visual
   * size variants (`'sm' | 'default' | 'lg'`) because in practice almost
   * no one uses the native character-width `size` attribute, while
   * visual sizing is a near-universal need.
   *
   * If you need the native character-width behavior, set it via
   * `htmlSize` on the underlying DOM through a `ref`, or render a plain
   * `<input>` instead.
   *
   * See the package README's "Sizing" section for more.
   */
  size?: 'sm' | 'default' | 'lg'
  /**
   * Validation affordance. Tints the border and wires `aria-invalid`:
   * - `'valid'` → green border, trailing check icon, `aria-invalid={false}`
   * - `'invalid'` → destructive border, `aria-invalid={true}`
   *
   * When the prop is not given, the input is rendered without a wrapper, unless `leadingIcon` or
   * `trailingIcon` is given. `validationState={undefined}` keeps the wrapper, so that a field can become invalid
   * while somebody types in it.
   */
  validationState?: InputValidationState
  /**
   * Optional icon rendered inside the input's left padding. When this prop
   * (or `validationState`) is given, the input is wrapped in a relative
   * `<div>` and gains left padding to make room for the icon.
   */
  leadingIcon?: React.ReactNode
  /**
   * Optional icon at the end of the input, after the check of a valid one. It
   * is decoration: a press on it reaches the input. A button there belongs in
   * an `InputGroup`.
   */
  trailingIcon?: React.ReactNode
}

const CheckIcon = (
  <svg
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    className="size-4"
  >
    <polyline points="20 6 9 17 4 12" />
  </svg>
)

/**
 * Input component — renders a styled input with size support.
 *
 * Uses the headless @refraction-ui/input core for state, ARIA, and data attributes.
 * Styling via Tailwind utility classes (no external CSS-in-JS).
 */
export const Input = React.forwardRef<HTMLInputElement, InputProps>(
  function Input(allProps, ref) {
    const {
      type = 'text',
      size,
      className,
      disabled,
      readOnly,
      required,
      validationState,
      leadingIcon,
      trailingIcon,
      'aria-invalid': ariaInvalid,
      ...props
    } = allProps
    // The core owns the `aria-invalid` derivation and the validation border
    // tokens; the React layer only does DOM composition (wrapper + icons).
    const api = createInput({
      type: type as import('@refraction-ui/input').InputType,
      disabled,
      readOnly,
      required,
      'aria-invalid': ariaInvalid === undefined ? undefined : ariaInvalid === true || ariaInvalid === 'true',
      validationState,
    })

    // Decided by which props are given, not by their values: a field that gained its wrapper when
    // `validationState` went from undefined to 'invalid' would be a new element, without the focus
    // and the text of the old one.
    const hasWrapper = 'leadingIcon' in allProps || 'trailingIcon' in allProps || 'validationState' in allProps
    // An explicit `aria-invalid` wins over `validationState`, so no check on an invalid input.
    const showsCheck = validationState === 'valid' && api.ariaProps['aria-invalid'] !== true
    const iconDisabled = disabled ? 'true' : 'false'

    const classes = cn(
      inputVariants({ size, validationState }),
      leadingIcon != null && inputLeadingIconPadding,
      trailingIcon != null
        ? showsCheck ? inputTrailingIconsPadding : inputTrailingIconPadding
        : showsCheck && inputTrailingIconPadding,
      className,
    )

    const inputEl = (
      <input
        ref={ref}
        type={type}
        className={classes}
        disabled={disabled}
        readOnly={readOnly}
        required={required}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      />
    )

    if (!hasWrapper) {
      return inputEl
    }

    return (
      <div className="relative">
        {leadingIcon != null && (
          <span
            aria-hidden="true"
            data-slot="input-leading-icon"
            className={inputIconVariants({ side: 'leading', disabled: iconDisabled })}
          >
            {leadingIcon}
          </span>
        )}
        {inputEl}
        {showsCheck && (
          <span
            aria-hidden="true"
            data-slot="input-valid-icon"
            className={inputIconVariants({
              side: trailingIcon != null ? 'beforeTrailingIcon' : 'trailing',
              disabled: iconDisabled,
            })}
          >
            {CheckIcon}
          </span>
        )}
        {trailingIcon != null && (
          <span
            aria-hidden="true"
            data-slot="input-trailing-icon"
            className={inputIconVariants({ side: 'trailingIcon', disabled: iconDisabled })}
          >
            {trailingIcon}
          </span>
        )}
      </div>
    )
  },
)
