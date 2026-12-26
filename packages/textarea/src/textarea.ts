import type { AccessibilityProps } from '@refraction-ui/shared'
import { textareaTokens } from './textarea.styles.js'

export interface TextareaProps {
  disabled?: boolean
  readOnly?: boolean
  required?: boolean
  'aria-invalid'?: boolean
  /** Rows shown at least. */
  rows?: number
  /**
   * Grow with the text up to this many rows, then scroll. A browser without
   * `field-sizing` keeps `rows` and scrolls from there.
   */
  maxRows?: number
}

export interface TextareaAPI {
  /** ARIA attributes to spread on the element */
  ariaProps: Partial<AccessibilityProps> & { 'aria-invalid'?: boolean; 'aria-required'?: boolean }
  /** Data attributes for CSS styling hooks */
  dataAttributes: Record<string, string>
  /** Inline style to spread on the element: empty unless `maxRows` is set */
  style: Record<string, string>
}

/** The height of a text area that shows `rows` lines, with its padding and outline. */
function heightOfRows(rows: number): string {
  const { 'padding-y': padding, 'border-width': border } = textareaTokens.tokens
  return `calc(${rows} * 1lh + 2 * var(${padding.variable},${padding.fallback}) + 2 * var(${border.variable},${border.fallback}))`
}

export function createTextarea(props: TextareaProps = {}): TextareaAPI {
  const {
    disabled = false,
    readOnly = false,
    required = false,
    'aria-invalid': ariaInvalid,
    rows,
    maxRows,
  } = props

  const ariaProps: TextareaAPI['ariaProps'] = {}

  if (disabled) {
    ariaProps['aria-disabled'] = true
  }

  if (ariaInvalid) {
    ariaProps['aria-invalid'] = true
  }

  if (required) {
    ariaProps['aria-required'] = true
  }

  const dataAttributes: Record<string, string> = {}

  if (disabled) {
    dataAttributes['data-disabled'] = ''
  }

  if (readOnly) {
    dataAttributes['data-readonly'] = ''
  }

  if (ariaInvalid) {
    dataAttributes['data-invalid'] = ''
  }

  const style: Record<string, string> = {}

  if (maxRows !== undefined && maxRows > 0) {
    style.fieldSizing = 'content'
    style.maxHeight = heightOfRows(maxRows)
    // `field-sizing: content` makes the browser ignore `rows`.
    if (rows !== undefined) style.minHeight = heightOfRows(Math.min(rows, maxRows))
  }

  return {
    ariaProps,
    dataAttributes,
    style,
  }
}
