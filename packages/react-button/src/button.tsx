import * as React from 'react'
import {
  createButton,
  buttonVariants,
  getButtonType,
  resolveButtonVariant,
  type ButtonVariant,
  type ButtonSize,
} from '@refraction-ui/button'
import { useShortcut, ShortcutHint } from '@refraction-ui/react-keyboard-shortcut'
import { cn } from '@refraction-ui/shared'

export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant
  size?: ButtonSize
  /** Shows a spinner. The button keeps the focus meanwhile; a press does nothing and sends no form. */
  loading?: boolean
  asChild?: boolean
  shortcut?: string
  action?: string
  /**
   * Extend the hit area to at least 44×44 CSS px without changing the
   * button's visual size or layout — for icon buttons that must meet the
   * WCAG 2.5.5 target size.
   */
  touchTarget?: boolean
}

/** A press that does nothing, as on a disabled button. */
function ignoreClick(event: React.MouseEvent) {
  event.preventDefault()
  event.stopPropagation()
}

/**
 * Button component — renders a styled button with variant and size support.
 *
 * Uses the headless @refraction-ui/button core for state, ARIA, and keyboard handling.
 * Styling via Tailwind utility classes (no external CSS-in-JS).
 */
export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  function Button({ variant, size, loading, asChild, className, disabled, children, shortcut, action, touchTarget = false, ...props }, ref) {
    // `primary` is an ecosystem-muscle-memory alias for `default` — resolve it
    // here so styling, aria, and data attributes all see the canonical variant.
    // See issue #201.
    const resolvedVariant = resolveButtonVariant(variant)
    const api = createButton({ variant: resolvedVariant, size, disabled, loading, asChild, type: props.type, touchTarget })
    const classes = cn(
      buttonVariants({ variant: resolvedVariant, size, touchTarget: touchTarget ? 'true' : 'false' }),
      className,
    )
    
    const internalRef = React.useRef<HTMLButtonElement>(null)
    const mergedRef = React.useCallback(
      (node: HTMLButtonElement | null) => {
        internalRef.current = node
        if (typeof ref === 'function') ref(node)
        else if (ref) ref.current = node
      },
      [ref]
    )

    useShortcut({
      shortcut,
      action,
      enabled: !disabled && !loading && (!!shortcut || !!action),
      onTrigger: () => {
        internalRef.current?.click()
      },
    })

    const blocked = loading ? { onClick: ignoreClick } : undefined

    // When asChild, render the child element directly with button props merged in.
    // This allows <Button asChild><a href="/">Link</a></Button>
    if (asChild && React.isValidElement(children)) {
      return React.cloneElement(children as React.ReactElement<Record<string, unknown>>, {
        ref: mergedRef,
        className: cn(classes, (children.props as Record<string, unknown>).className as string, 'relative'),
        // `type` is only meaningful on a <button>; forcing type="button" onto
        // an <a> changes its semantics (it becomes a MIME-type hint).
        ...(children.type === 'button' || props.type ? { type: getButtonType({ type: props.type }) } : {}),
        ...api.ariaProps,
        ...api.dataAttributes,
        ...props,
        ...blocked,
        children: (
          <>
            {(shortcut || action) && <ShortcutHint shortcut={shortcut} action={action} className="right-4" />}
            {(children.props as Record<string, unknown>).children}
          </>
        )
      })
    }

    return (
      <button
        ref={mergedRef}
        type={getButtonType({ type: props.type }) as 'button' | 'submit' | 'reset'}
        className={cn(classes, 'relative')}
        disabled={disabled}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
        {...blocked}
      >
        {(shortcut || action) && <ShortcutHint shortcut={shortcut} action={action} className="right-4" />}
        {loading && (
          <svg
            className="animate-spin motion-reduce:animate-none h-4 w-4"
            xmlns="http://www.w3.org/2000/svg"
            fill="none"
            viewBox="0 0 24 24"
            aria-hidden="true"
          >
            <circle
              className="opacity-25"
              cx="12"
              cy="12"
              r="10"
              stroke="currentColor"
              strokeWidth="4"
            />
            <path
              className="opacity-75"
              fill="currentColor"
              d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
            />
          </svg>
        )}
        {children}
      </button>
    )
  },
)
