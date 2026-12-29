import * as React from 'react'
import {
  createContentProtection,
  contentProtectionAreaVariants,
  contentProtectionContentVariants,
  contentProtectionOverlayClass,
  contentProtectionScrimClass,
  contentProtectionVariants,
  getWatermarkTile,
  watermarkVariants,
  type ContentProtectionProps as CoreContentProtectionProps,
  type WatermarkConfig,
} from '@refraction-ui/content-protection'
import { cn } from '@refraction-ui/shared'

export interface ContentProtectionProps
  extends React.HTMLAttributes<HTMLDivElement>,
    CoreContentProtectionProps {
  /**
   * Whether the content is locked: blurred and out of reach. Once it is given,
   * `true` or `false`, the content stands in an element of its own, so that it
   * keeps its state as it is unlocked. Default: false
   */
  isLocked?: boolean
  /** What stands over locked content, such as an offer to subscribe. */
  overlay?: React.ReactNode
}

/** The text all over the content, too faint to get in the way of reading. */
function Watermark({ config }: { config: WatermarkConfig }) {
  // A page can hold several watermarks, and a pattern is found by its id.
  const id = `rfr-watermark-${React.useId().replace(/[^\w-]/g, '')}`
  const tile = getWatermarkTile(config.text)
  return (
    <div className={watermarkVariants()} style={config.style as React.CSSProperties} aria-hidden="true">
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
              // Left to right, or a right-to-left page would start each copy at its end and cut it off.
              <text key={`${x} ${y}`} x={`${x}em`} y={`${y}em`} fill="currentColor" direction="ltr">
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
 * and optionally renders a watermark over them, or locks them.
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
      watermarkOpacity,
      watermarkAngle,
      isLocked,
      overlay,
      blurSigma,
      absorbPointersWhenLocked,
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
      watermarkOpacity,
      watermarkAngle,
      isLocked,
      blurSigma,
      absorbPointersWhenLocked,
    })
    const { lock } = api
    const locked = lock ? 'true' : 'false'
    const absorbing = lock?.absorbing ?? false
    const covered = Boolean(lock && overlay)

    // Set by hand: React 18 and React 19 do not take the same value for `inert`.
    const contentRef = React.useRef<HTMLDivElement>(null)
    React.useEffect(() => {
      const content = contentRef.current
      if (!absorbing || !content) return
      content.setAttribute('inert', '')
      return () => content.removeAttribute('inert')
    }, [absorbing])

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
        {isLocked === undefined ? (
          children
        ) : (
          <div className={contentProtectionAreaVariants({ locked })}>
            <div
              ref={contentRef}
              className={contentProtectionContentVariants({ locked, absorbing: absorbing ? 'true' : 'false' })}
              style={lock?.style}
              aria-hidden={lock?.blurred ? true : undefined}
            >
              {children}
            </div>
            {covered && <div className={contentProtectionOverlayClass}>{overlay}</div>}
          </div>
        )}
        {covered && <div className={contentProtectionScrimClass} />}
        {api.watermarkConfig && <Watermark config={api.watermarkConfig} />}
      </div>
    )
  },
)
