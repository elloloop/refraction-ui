import * as React from 'react'
import {
  createMediaFrame,
  type MediaFrameLabelAlignment,
  type MediaFrameLabelPosition,
  type MediaFrameRatio,
  type MediaFrameTone,
} from '@refraction-ui/media-frame'
import { cn, devWarn } from '@refraction-ui/shared'

export type { MediaFrameLabelAlignment, MediaFrameLabelPosition, MediaFrameRatio, MediaFrameTone }

export interface MediaFrameProps extends React.HTMLAttributes<HTMLDivElement> {
  /**
   * Width ÷ height: a number, `"16:9"` or `"16/9"`. An unusable one is a square.
   *
   * @default 1
   */
  aspectRatio?: MediaFrameRatio
  /** Optional corner caption, such as a format, size or timestamp. */
  label?: React.ReactNode
  /**
   * The corner the caption sits in. `start` and `end` follow the writing direction.
   *
   * @default 'top-start'
   */
  labelAlignment?: MediaFrameLabelAlignment
  /**
   * The surface behind the media: the muted one, or the theme's tertiary accent.
   *
   * @default 'default'
   */
  tone?: MediaFrameTone
  /** @deprecated Use `aspectRatio`. */
  ratio?: MediaFrameRatio
  /** @deprecated Use `labelAlignment`. */
  labelPosition?: MediaFrameLabelAlignment
}

/**
 * MediaFrame — a fixed-aspect box for rendered media on a letterbox surface,
 * with an optional corner caption. Children fill it however they choose; an
 * `absolute inset-0` image or video with `object-cover` / `object-contain` is
 * the usual fit.
 */
export const MediaFrame = React.forwardRef<HTMLDivElement, MediaFrameProps>(function MediaFrame(
  { aspectRatio, label, labelAlignment, tone, ratio, labelPosition, className, style, children, ...props },
  ref,
) {
  const api = createMediaFrame({ aspectRatio, labelAlignment, tone, ratio, labelPosition })
  if (!api.ratioValid) {
    devWarn(
      'react-media-frame/invalid-ratio',
      'MediaFrame could not use its aspectRatio and fell back to a square. Pass a positive number, "w:h" or "w/h".',
      { aspectRatio: aspectRatio ?? ratio },
    )
  }
  const hasLabel = label != null && label !== false
  return (
    <div
      ref={ref}
      className={cn(api.rootClass, className)}
      style={{ aspectRatio: api.aspectRatio, ...style }}
      {...api.dataAttributes}
      {...props}
    >
      {children}
      {hasLabel && (
        <span data-slot="media-frame-label" className={api.labelClass}>
          {label}
        </span>
      )}
    </div>
  )
})
