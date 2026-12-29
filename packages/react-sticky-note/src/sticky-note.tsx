import * as React from 'react'
import {
  createStickyNote,
  stickyNoteVariants,
  stickyNoteTextClass,
  stickyNoteFieldClass,
  stickyNoteAuthorClass,
  type StickyNoteColor,
} from '@refraction-ui/sticky-note'
import { cn } from '@refraction-ui/shared'

export type { StickyNoteColor }

export interface StickyNoteProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content' | 'onSelect'> {
  /** Color of the sticky note. */
  color?: StickyNoteColor
  /** Text content of the note. */
  text?: string
  /** Called when the text changes (makes text editable via a textarea). */
  onTextChange?: (value: string) => void
  /** Optional author name shown in the note footer. */
  author?: string
  /** Absolute x position in pixels (for board/canvas placement). */
  x?: number
  /** Absolute y position in pixels (for board/canvas placement). */
  y?: number
  /** Whether the note can be dragged. Requires `onMove` to receive updates. */
  draggable?: boolean
  /** Called with the new `{ x, y }` position on every step of a drag. */
  onMove?: (position: { x: number; y: number }) => void
}

/**
 * StickyNote — a draggable colored note for whiteboard / canvas surfaces.
 *
 * - `color` selects the soft-tint palette (yellow, pink, blue, green, purple, orange).
 * - `text` + `onTextChange` switch to an editable textarea; without `onTextChange` the
 *   text is static.
 * - `x` / `y` absolutely position the note; pair with `draggable` + `onMove` for
 *   drag-to-reposition. Drag is implemented via pointer events and is SSR-safe (no
 *   handlers attach until the component mounts on the client).
 * - Forwards the ref to the outer `<div>`.
 */
export const StickyNote = React.forwardRef<HTMLDivElement, StickyNoteProps>(
  function StickyNote(
    {
      color = 'yellow',
      text,
      onTextChange,
      author,
      x,
      y,
      draggable = false,
      onMove,
      className,
      style,
      children,
      ...props
    },
    ref,
  ) {
    const { ariaProps, dataAttributes } = createStickyNote({ color })
    const canDrag = draggable && onMove != null

    // Drag state — kept in refs to avoid re-renders during drag.
    const dragOrigin = React.useRef<{ pointerX: number; pointerY: number; noteX: number; noteY: number } | null>(null)

    const placed = x !== undefined && y !== undefined
    const positionStyle: React.CSSProperties = placed ? { position: 'absolute', left: x, top: y } : {}

    // The field is as high as its text, from its two rows up.
    const fieldRef = React.useRef<HTMLTextAreaElement>(null)
    React.useLayoutEffect(() => {
      const field = fieldRef.current
      if (!field) return
      field.style.height = 'auto'
      if (field.scrollHeight) field.style.height = `${field.scrollHeight}px`
    }, [text, onTextChange != null])
    // A field reached by the keyboard is written on at its end.
    const fieldPressed = React.useRef(false)

    const handlePointerDown = React.useCallback(
      (e: React.PointerEvent<HTMLDivElement>) => {
        if (!canDrag) return
        // Only primary button.
        if (e.button !== 0) return
        // A press on a control is for the control: it places the caret, or follows a link.
        if (e.target instanceof Element && e.target.closest('a, button, input, select, textarea')) return
        e.currentTarget.setPointerCapture(e.pointerId)
        dragOrigin.current = {
          pointerX: e.clientX,
          pointerY: e.clientY,
          noteX: x ?? 0,
          noteY: y ?? 0,
        }
      },
      [canDrag, x, y],
    )

    const handlePointerMove = React.useCallback(
      (e: React.PointerEvent<HTMLDivElement>) => {
        if (!dragOrigin.current || !onMove) return
        const dx = e.clientX - dragOrigin.current.pointerX
        const dy = e.clientY - dragOrigin.current.pointerY
        onMove({ x: dragOrigin.current.noteX + dx, y: dragOrigin.current.noteY + dy })
      },
      [onMove],
    )

    const handlePointerUp = React.useCallback(() => {
      dragOrigin.current = null
    }, [])

    return (
      <div
        ref={ref}
        className={cn(stickyNoteVariants({ color, draggable: canDrag ? 'true' : 'false', placed: placed ? 'true' : 'false' }), className)}
        style={{ ...positionStyle, ...style }}
        {...ariaProps}
        {...dataAttributes}
        onPointerDown={canDrag ? handlePointerDown : undefined}
        onPointerMove={canDrag ? handlePointerMove : undefined}
        onPointerUp={canDrag ? handlePointerUp : undefined}
        onPointerCancel={canDrag ? handlePointerUp : undefined}
        {...props}
      >
        {onTextChange != null ? (
          <textarea
            ref={fieldRef}
            className={cn(stickyNoteTextClass, stickyNoteFieldClass)}
            onPointerDown={() => (fieldPressed.current = true)}
            onFocus={(e) => {
              const field = e.currentTarget
              if (!fieldPressed.current) field.setSelectionRange(field.value.length, field.value.length)
            }}
            onBlur={() => (fieldPressed.current = false)}
            aria-label={props['aria-label'] ?? 'Note'}
            value={text ?? ''}
            onChange={(e) => onTextChange(e.target.value)}
            placeholder="Type a note…"
          />
        ) : (
          <p className={`${stickyNoteTextClass} whitespace-pre-wrap`}>{text ?? children}</p>
        )}
        {author != null && (
          <span className={stickyNoteAuthorClass}>{author}</span>
        )}
      </div>
    )
  },
)
