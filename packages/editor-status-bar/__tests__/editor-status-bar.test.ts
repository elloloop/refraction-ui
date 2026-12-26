import { describe, it, expect } from 'vitest'
import {
  formatCursorPosition,
  partitionSegments,
  createEditorStatusBar,
  createStatusSegments,
  editorStatusBarTokens,
  editorStatusBarVariants,
  statusBarGroupClass,
  statusBarGroupEndClass,
  statusBarSegmentVariants,
  type StatusSegment,
} from '../src/index.js'

describe('formatCursorPosition', () => {
  it('formats line and column as IDE string', () => {
    expect(formatCursorPosition(17, 1)).toBe('Ln 17, Col 1')
  })

  it('handles double-digit column', () => {
    expect(formatCursorPosition(1, 42)).toBe('Ln 1, Col 42')
  })
})

describe('partitionSegments', () => {
  const segments: StatusSegment[] = [
    { id: 'cursor', label: 'Ln 17, Col 1', align: 'left' },
    { id: 'indent', label: 'Spaces: 4', align: 'left' },
    { id: 'lang', label: 'Python 3.11.4', align: 'right' },
    { id: 'encoding', label: 'UTF-8', align: 'right' },
    { id: 'eol', label: 'LF' }, // defaults to left
  ]

  it('splits by align, preserving order', () => {
    const { left, right } = partitionSegments(segments)
    expect(left.map((s) => s.id)).toEqual(['cursor', 'indent', 'eol'])
    expect(right.map((s) => s.id)).toEqual(['lang', 'encoding'])
  })

  it('returns empty groups for an empty array', () => {
    const { left, right } = partitionSegments([])
    expect(left).toHaveLength(0)
    expect(right).toHaveLength(0)
  })

  it('treats undefined align as left', () => {
    const { left } = partitionSegments([{ id: 'a', label: 'A' }])
    expect(left[0].id).toBe('a')
  })
})

describe('createStatusSegments', () => {
  it('has a segment for each value, at the end of the bar where editors have it', () => {
    const segments = createStatusSegments({
      line: 17,
      col: 1,
      indentation: 'Spaces: 4',
      language: 'Python',
      encoding: 'UTF-8',
      eol: 'LF',
      status: 'Saved',
    })
    expect(segments.map(({ label, align, tone }) => [label, align, tone])).toEqual([
      ['Ln 17, Col 1', 'left', 'default'],
      ['Spaces: 4', 'left', 'muted'],
      ['Python', 'right', 'accent'],
      ['UTF-8', 'right', 'muted'],
      ['LF', 'right', 'muted'],
      ['Saved', 'right', 'muted'],
    ])
  })

  it('leaves out what is not given or empty, and a line without its column', () => {
    expect(createStatusSegments({ line: 3, language: '', eol: 'LF' }).map(({ id }) => id)).toEqual(['eol'])
  })

  it('keeps quiet about where the cursor is, and about nothing else', () => {
    const segments = createStatusSegments({ line: 1, col: 1, status: 'Saved' })
    expect(segments.filter(({ quiet }) => quiet).map(({ id }) => id)).toEqual(['cursor'])
  })
})

describe('createEditorStatusBar', () => {
  it('returns role="status" for live-region semantics', () => {
    const { ariaProps } = createEditorStatusBar()
    expect(ariaProps.role).toBe('status')
  })

  it('returns aria-live="polite" so updates are non-interruptive', () => {
    const { ariaProps } = createEditorStatusBar()
    expect(ariaProps['aria-live']).toBe('polite')
  })

  it('has only what changed said, not the whole bar again', () => {
    expect(createEditorStatusBar().ariaProps['aria-atomic']).toBe(false)
  })

  it('includes a data-component attribute for styling hooks', () => {
    const { dataAttributes } = createEditorStatusBar()
    expect(dataAttributes['data-component']).toBe('editor-status-bar')
  })
})

describe('editor status bar look', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      editorStatusBarVariants(),
      statusBarGroupClass,
      statusBarGroupEndClass,
      ...(['default', 'muted', 'accent'] as const).map((tone) => statusBarSegmentVariants({ tone })),
    ].join(' ')
    for (const { variable, fallback } of Object.values(editorStatusBarTokens.tokens)) {
      // A class writes a space of the value as an underscore.
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})
