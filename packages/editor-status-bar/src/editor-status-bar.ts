import type { AccessibilityProps } from '@refraction-ui/shared'

/** Horizontal alignment of a segment within the bar. */
export type StatusSegmentAlign = 'left' | 'right'

/** Visual tone / emphasis of a segment. */
export type StatusSegmentTone = 'default' | 'muted' | 'accent'

/** A single labelled item rendered in the status bar. */
export interface StatusSegment {
  /** Unique identifier for the segment. */
  id: string
  /** Text displayed in the segment. */
  label: string
  /** Which side of the bar this segment lives on. Defaults to `'left'`. */
  align?: StatusSegmentAlign
  /** Visual tone. Defaults to `'default'`. */
  tone?: StatusSegmentTone
  /**
   * Whether a screen reader leaves out its changes, for one that changes with
   * every key. Defaults to `false`.
   */
  quiet?: boolean
}

/** What most editors tell about their file, each given as a value of its own. */
export interface EditorStatusBarConvenienceProps {
  /** Current line number (1-indexed). */
  line?: number
  /** Current column number (1-indexed). */
  col?: number
  /** Indentation descriptor, e.g. `'Spaces: 4'` or `'Tab Size: 2'`. */
  indentation?: string
  /** Language / runtime label, e.g. `'Python 3.11.4'`. */
  language?: string
  /** File encoding, e.g. `'UTF-8'`. */
  encoding?: string
  /** End-of-line sequence, e.g. `'LF'` or `'CRLF'`. */
  eol?: string
  /** Persistence status label, e.g. `'Auto-saved'` or `'Unsaved changes'`. */
  status?: string
}

/** Return value of {@link createEditorStatusBar}. */
export interface EditorStatusBarAPI {
  /** ARIA attributes to spread on the bar element. */
  ariaProps: Partial<AccessibilityProps>
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Format a cursor position as the canonical IDE string "Ln {line}, Col {col}".
 *
 * @example
 * formatCursorPosition(17, 1) // → 'Ln 17, Col 1'
 */
export function formatCursorPosition(line: number, col: number): string {
  return `Ln ${line}, Col ${col}`
}

/**
 * The segments of an editor that gives its values one by one. What is left out
 * or empty has none.
 *
 * Left group: cursor position (if line and col are given), indentation.
 * Right group: language, encoding, eol, status.
 */
export function createStatusSegments(props: EditorStatusBarConvenienceProps): StatusSegment[] {
  const { line, col, indentation, language, encoding, eol, status } = props
  const segments: StatusSegment[] = [
    {
      id: 'cursor',
      label: line !== undefined && col !== undefined ? formatCursorPosition(line, col) : '',
      align: 'left',
      tone: 'default',
      quiet: true,
    },
    { id: 'indentation', label: indentation ?? '', align: 'left', tone: 'muted' },
    { id: 'language', label: language ?? '', align: 'right', tone: 'accent' },
    { id: 'encoding', label: encoding ?? '', align: 'right', tone: 'muted' },
    { id: 'eol', label: eol ?? '', align: 'right', tone: 'muted' },
    { id: 'status', label: status ?? '', align: 'right', tone: 'muted' },
  ]
  return segments.filter((segment) => segment.label)
}

/**
 * Partition a flat list of segments into left- and right-aligned groups,
 * preserving insertion order within each group.
 */
export function partitionSegments(segments: StatusSegment[]): {
  left: StatusSegment[]
  right: StatusSegment[]
} {
  const left: StatusSegment[] = []
  const right: StatusSegment[] = []
  for (const seg of segments) {
    if (seg.align === 'right') {
      right.push(seg)
    } else {
      left.push(seg)
    }
  }
  return { left, right }
}

/**
 * Build the framework-agnostic ARIA and data attributes for the status bar
 * container.
 *
 * The bar uses `role="status"` with `aria-live="polite"` so screen readers
 * announce updates (e.g. that the file is saved) without interrupting the user.
 * They say the segment that changed and not the whole bar again.
 */
export function createEditorStatusBar(): EditorStatusBarAPI {
  const ariaProps: Partial<AccessibilityProps> = {
    role: 'status',
    'aria-live': 'polite',
    'aria-atomic': false,
  }

  const dataAttributes: Record<string, string> = {
    'data-component': 'editor-status-bar',
  }

  return { ariaProps, dataAttributes }
}
