import * as React from 'react'
import {
  createEditorStatusBar,
  createStatusSegments,
  partitionSegments,
  editorStatusBarVariants,
  statusBarGroupClass,
  statusBarGroupEndClass,
  statusBarGroupStartClass,
  statusBarSegmentVariants,
  type EditorStatusBarConvenienceProps,
  type StatusSegment,
  type StatusSegmentAlign,
  type StatusSegmentTone,
} from '@refraction-ui/editor-status-bar'
import { cn } from '@refraction-ui/shared'

export type { EditorStatusBarConvenienceProps, StatusSegment, StatusSegmentAlign, StatusSegmentTone }

export interface EditorStatusBarProps
  extends React.HTMLAttributes<HTMLDivElement>,
    EditorStatusBarConvenienceProps {
  /**
   * Explicit list of segments. When provided, the convenience props (`line`,
   * `col`, `language`, etc.) are ignored and you have full control over which
   * segments appear and where.
   */
  segments?: StatusSegment[]
}

/**
 * EditorStatusBar — an IDE-style bottom bar.
 *
 * Accepts either an explicit `segments` array for full control, or the
 * convenience props (`line`, `col`, `language`, `encoding`, `indentation`,
 * `eol`, `status`) which are assembled into a standard left/right layout
 * automatically.
 *
 * Uses `role="status"` with `aria-live="polite"` so what changes is announced
 * to screen readers without interrupting flow; where the cursor is, is not.
 */
export const EditorStatusBar = React.forwardRef<
  HTMLDivElement,
  EditorStatusBarProps
>(
  function EditorStatusBar(
    {
      segments: segmentsProp,
      line,
      col,
      indentation,
      language,
      encoding,
      eol,
      status,
      className,
      ...props
    },
    ref,
  ) {
    const segments = segmentsProp ?? createStatusSegments({
      line,
      col,
      indentation,
      language,
      encoding,
      eol,
      status,
    })

    const { left, right } = partitionSegments(segments)
    const api = createEditorStatusBar()

    return (
      <div
        ref={ref}
        className={cn(editorStatusBarVariants(), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        <div className={cn(statusBarGroupClass, statusBarGroupStartClass)}>
          {left.map((seg) => (
            <span
              key={seg.id}
              aria-live={seg.quiet ? 'off' : undefined}
              className={statusBarSegmentVariants({ tone: seg.tone ?? 'default' })}
            >
              {seg.label}
            </span>
          ))}
        </div>
        <div className={cn(statusBarGroupClass, statusBarGroupEndClass)}>
          {right.map((seg) => (
            <span
              key={seg.id}
              aria-live={seg.quiet ? 'off' : undefined}
              className={statusBarSegmentVariants({ tone: seg.tone ?? 'default' })}
            >
              {seg.label}
            </span>
          ))}
        </div>
      </div>
    )
  },
)
