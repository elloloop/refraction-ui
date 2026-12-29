import * as React from 'react'
import {
  createButton,
  buttonVariants,
  buttonLoadingClass,
  buttonSpinnerClass,
  buttonSpinnerIconClass,
  buttonStackVariants,
  buttonStackPartVariants,
  getButtonType,
  isSquareButtonSize,
  resolveButtonVariant,
  type ButtonVariant,
  type ButtonSize,
} from '@refraction-ui/button'
import { useAriaKeyShortcuts, useShortcut, ShortcutHint } from '@refraction-ui/react-keyboard-shortcut'
import { cn } from '@refraction-ui/shared'

export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant
  size?: ButtonSize
  /**
   * Shows a spinner in the place of the content. The button keeps its width, its
   * name and the focus meanwhile; a press does nothing and sends no form.
   */
  loading?: boolean
  /**
   * Words beside the spinner while the button loads, such as `Saving…`. They are
   * its name meanwhile. A square button shows the spinner alone.
   */
  loadingLabel?: string
  asChild?: boolean
  /**
   * Keys that press the button from anywhere on the page, as in `Alt+N`. `Mod` is
   * ⌘ on a Mac and Ctrl elsewhere. Inside a `ShortcutProvider` they show on the
   * button while Alt is held.
   */
  shortcut?: string
  /** In place of `shortcut`: a common action, such as `save`, with its usual keys. */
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

const spinner = (
  <svg
    className={buttonSpinnerIconClass}
    xmlns="http://www.w3.org/2000/svg"
    fill="none"
    viewBox="0 0 24 24"
    aria-hidden="true"
  >
    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
    <path
      className="opacity-75"
      fill="currentColor"
      d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
    />
  </svg>
)

/** The content with the spinner in its place while the button loads, and beside it the `words` for that time. */
function withSpinner(content: React.ReactNode, loading: boolean, words: string | undefined) {
  if (words === undefined) {
    return (
      <>
        {content}
        {loading && (
          <span data-button-spinner="" className={buttonSpinnerClass}>
            {spinner}
          </span>
        )}
      </>
    )
  }
  const state = loading ? 'true' : 'false'
  return (
    <span className={buttonStackVariants({ loading: state })}>
      <span className={buttonStackPartVariants({ loading: state })}>{content}</span>
      {loading && (
        <span className={buttonStackPartVariants({ part: 'words', loading: state })}>
          {spinner}
          <span className="truncate">{words}</span>
        </span>
      )}
    </span>
  )
}

/**
 * Button component — renders a styled button with variant and size support.
 *
 * Uses the headless @refraction-ui/button core for state, ARIA, and keyboard handling.
 * Styling via Tailwind utility classes (no external CSS-in-JS).
 */
export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  function Button({ variant, size, loading = false, loadingLabel, asChild, className, disabled, children, shortcut, action, touchTarget = false, ...props }, ref) {
    // `primary` is an ecosystem-muscle-memory alias for `default` — resolve it
    // here so styling, aria, and data attributes all see the canonical variant.
    // See issue #201.
    const resolvedVariant = resolveButtonVariant(variant)
    const api = createButton({ variant: resolvedVariant, size, disabled, loading, loadingLabel, asChild, type: props.type, touchTarget })
    const words = api.loadingWords
    const classes = cn(
      buttonVariants({
        variant: resolvedVariant,
        size,
        touchTarget: touchTarget ? 'true' : 'false',
        pressable: api.isInteractive ? 'true' : 'false',
      }),
      loading && words === undefined && buttonLoadingClass,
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

    const pressable = !disabled && !loading
    const { keys } = useShortcut({
      shortcut,
      action,
      enabled: pressable && (!!shortcut || !!action),
      // Behind an open dialog the page can take no press, and its keys are the dialog's.
      isReady: () => !internalRef.current?.closest('[inert]'),
      onTrigger: () => {
        internalRef.current?.click()
      },
    })

    const keyShortcuts = useAriaKeyShortcuts(pressable ? keys : [])
    const ariaProps = { ...api.ariaProps, ...(keyShortcuts ? { 'aria-keyshortcuts': keyShortcuts } : {}) }

    const whileLoading = loading
      ? { onClick: ignoreClick, ...(loadingLabel ? { 'aria-label': loadingLabel } : {}) }
      : undefined
    // A link has no `disabled` of its own: it would still be followed.
    const whileOff = disabled ? { onClick: ignoreClick } : undefined
    const hint = pressable && (shortcut || action) && (
      <ShortcutHint shortcut={shortcut} action={action} className={isSquareButtonSize(size) ? undefined : 'end-4'} />
    )

    // When asChild, render the child element directly with button props merged in.
    // This allows <Button asChild><a href="/">Link</a></Button>
    if (asChild && React.isValidElement(children)) {
      const child = children as React.ReactElement<{ className?: string; children?: React.ReactNode }>
      return React.cloneElement(child as React.ReactElement<Record<string, unknown>>, {
        ref: mergedRef,
        className: cn(classes, child.props.className, 'relative'),
        // `type` is only meaningful on a <button>; forcing type="button" onto
        // an <a> changes its semantics (it becomes a MIME-type hint).
        ...(child.type === 'button' || props.type ? { type: getButtonType({ type: props.type }) } : {}),
        ...ariaProps,
        ...api.dataAttributes,
        ...props,
        ...whileOff,
        ...(disabled && child.type === 'button' ? { disabled: true } : {}),
        ...whileLoading,
        children: (
          <>
            {hint}
            {withSpinner(child.props.children, loading, words)}
          </>
        ),
      })
    }

    return (
      <button
        ref={mergedRef}
        type={getButtonType({ type: props.type }) as 'button' | 'submit' | 'reset'}
        className={cn(classes, 'relative')}
        disabled={disabled}
        {...ariaProps}
        {...api.dataAttributes}
        {...props}
        {...whileLoading}
      >
        {hint}
        {withSpinner(children, loading, words)}
      </button>
    )
  },
)
