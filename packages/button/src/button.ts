import type { AccessibilityProps, KeyboardHandlerMap } from '@refraction-ui/shared'
import { Keys } from '@refraction-ui/shared'

/**
 * `primary` is an alias of `default` — included so the universal React-ecosystem
 * muscle-memory (`<Button variant="primary">`) renders as the most-emphasized
 * button instead of falling through to the unstyled base. See issue #201.
 */
export type ButtonVariant =
  | 'default'
  | 'primary'
  | 'destructive'
  | 'outline'
  | 'secondary'
  | 'ghost'
  | 'link'
  // Issue #485 — soft tinted brand fill + a real second brand accent.
  | 'soft'
  | 'tertiary'

/** Variants that map to the same visual style as `default`. */
export const BUTTON_VARIANT_ALIASES: Partial<Record<ButtonVariant, ButtonVariant>> = {
  primary: 'default',
}

/** Resolve an alias to its canonical variant. Pass-through for unknown/undefined. */
export function resolveButtonVariant(variant: ButtonVariant | undefined): ButtonVariant | undefined {
  if (!variant) return variant
  return BUTTON_VARIANT_ALIASES[variant] ?? variant
}
export type ButtonSize = 'xs' | 'sm' | 'default' | 'lg' | 'icon' | 'icon-sm' | 'icon-xs'

/** Whether a size is a square for one icon, without room for words. */
export function isSquareButtonSize(size: ButtonSize | undefined): boolean {
  return size === 'icon' || size === 'icon-sm' || size === 'icon-xs'
}

export interface ButtonProps {
  variant?: ButtonVariant
  size?: ButtonSize
  disabled?: boolean
  /** Work is under way: the button keeps the focus, and a press does nothing. */
  loading?: boolean
  /** The words of a button that loads, such as `Saving…`, beside the spinner and as its name. */
  loadingLabel?: string
  asChild?: boolean
  type?: 'button' | 'submit' | 'reset'
  /**
   * Extend the hit area to at least 44×44 CSS px without changing the
   * button's visual size or layout (see `buttonTouchTargetStyles`).
   */
  touchTarget?: boolean
}

export interface ButtonAPI {
  /** ARIA attributes to spread on the element */
  ariaProps: Partial<AccessibilityProps>
  /** Keyboard handlers to attach */
  keyboardHandlers: KeyboardHandlerMap
  /** Whether interaction should be blocked */
  isInteractive: boolean
  /** Data attributes for CSS styling hooks */
  dataAttributes: Record<string, string>
  /**
   * The words that go beside the spinner. Without them, and in a square size,
   * the spinner is alone in the place of the content.
   */
  loadingWords: string | undefined
}

export function createButton(props: ButtonProps = {}): ButtonAPI {
  const { disabled = false, loading = false, loadingLabel, size, touchTarget = false } = props
  const isInteractive = !disabled && !loading

  const ariaProps: Partial<AccessibilityProps> = {}
  if (disabled) {
    ariaProps['aria-disabled'] = true
  }
  if (loading) {
    // Not `disabled`: that would take the focus away from whoever just pressed it.
    ariaProps['aria-disabled'] = true
    ariaProps['aria-busy'] = true
    if (loadingLabel) ariaProps['aria-label'] = loadingLabel
  }

  const dataAttributes: Record<string, string> = {}
  if (loading) {
    dataAttributes['data-loading'] = ''
  }
  if (disabled) {
    dataAttributes['data-disabled'] = ''
  }
  if (touchTarget) {
    dataAttributes['data-touch-target'] = ''
  }

  const keyboardHandlers: KeyboardHandlerMap = {}
  if (!isInteractive) {
    keyboardHandlers[Keys.Enter] = (e) => e.preventDefault()
    keyboardHandlers[Keys.Space] = (e) => e.preventDefault()
  }

  return {
    ariaProps,
    keyboardHandlers,
    isInteractive,
    dataAttributes,
    loadingWords: isSquareButtonSize(size) ? undefined : loadingLabel || undefined,
  }
}

export function getButtonType(props: ButtonProps): string {
  return props.type ?? 'button'
}
