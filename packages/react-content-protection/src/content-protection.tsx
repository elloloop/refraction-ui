import * as React from 'react'
import {
  createContentProtection,
  contentProtectionVariants,
  getWatermarkTile,
  watermarkVariants,
  type WatermarkConfig,
} from '@refraction-ui/content-protection'
import { cn } from '@refraction-ui/shared'

export interface ContentProtectionProps extends React.HTMLAttributes<HTMLDivElement> {
  /** Enable content protection. Default: true */
  enabled?: boolean
  /** Disable copy/cut. Default: true */
  disableCopy?: boolean
  /** Disable right-click context menu. Default: true */
  disableContextMenu?: boolean
  /** Watermark text overlay */
  watermarkText?: string
}

/** The text all over the content, too faint to get in the way of reading. */
function Watermark({ config }: { config: WatermarkConfig }) {
  // A page can hold several watermarks, and a pattern is found by its id.
  const id = `rfr-watermark-${React.useId().replace(/[^\w-]/g, '')}`
  const tile = getWatermarkTile(config.text)
  return (
    <div className={watermarkVariants()} aria-hidden="true">
      <svg width="100%" height="100%">
        <defs>
          <pattern
            id={id}
            width={`${tile.width}em`}
            height={`${tile.height}em`}
            patternUnits="userSpaceOnUse"
            patternTransform={`rotate(${config.angle})`}
          >
            {tile.texts.map(({ x, y }) => (
              <text key={`${x} ${y}`} x={`${x}em`} y={`${y}em`} fill="currentColor">
                {config.text}
              </text>
            ))}
          </pattern>
        </defs>
        <rect width="100%" height="100%" fill={`url(#${id})`} />
      </svg>
    </div>
  )
}

/**
 * ContentProtection component — wraps children to block copy/context menu
 * and optionally renders a watermark overlay.
 *
 * Uses the headless @refraction-ui/content-protection core for event handlers.
 */
export const ContentProtection = React.forwardRef<HTMLDivElement, ContentProtectionProps>(
  function ContentProtection(
    {
      enabled,
      disableCopy,
      disableContextMenu,
      watermarkText,
      className,
      children,
      ...props
    },
    ref,
  ) {
    const api = createContentProtection({
      enabled,
      disableCopy,
      disableContextMenu,
      watermarkText,
    })

    return (
      <div
        ref={ref}
        className={cn(contentProtectionVariants({ selectable: api.selectable ? 'true' : 'false' }), className)}
        {...api.dataAttributes}
        onCopy={api.eventHandlers.onCopy as React.ClipboardEventHandler}
        onCut={api.eventHandlers.onCut as React.ClipboardEventHandler}
        onContextMenu={api.eventHandlers.onContextMenu as React.MouseEventHandler}
        {...props}
      >
        {children}
        {api.watermarkConfig && <Watermark config={api.watermarkConfig} />}
      </div>
    )
  },
)
