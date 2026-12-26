import * as React from 'react'
import {
  createDeviceFrame,
  deviceFrameIndicatorClass,
  deviceFrameNotchVariants,
  deviceFrameScreenClass,
  deviceFrameVariants,
  type DeviceType,
  type DeviceOrientation,
} from '@refraction-ui/device-frame'
import { cn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// DeviceFrame
// ---------------------------------------------------------------------------

export interface DeviceFrameProps extends React.HTMLAttributes<HTMLDivElement> {
  /**
   * Which device is drawn.
   *
   * @default 'iphone'
   */
  device?: DeviceType
  /**
   * How it is held.
   *
   * @default 'portrait'
   */
  orientation?: DeviceOrientation
}

/**
 * DeviceFrame — a phone or a tablet around what it is given. A screen reader
 * takes it for one picture; an `aria-label` of your own says what is on it.
 */
export const DeviceFrame = React.forwardRef<HTMLDivElement, DeviceFrameProps>(
  function DeviceFrame(
    { device = 'iphone', orientation = 'portrait', className, style, children, ...props },
    ref,
  ) {
    const api = createDeviceFrame({ device, orientation })

    return (
      <div
        ref={ref}
        className={cn(deviceFrameVariants({ device, orientation }), className)}
        style={{
          width: `${api.dimensions.width}px`,
          height: `${api.dimensions.height}px`,
          ...style,
        }}
        // The black of a device is its own in every theme.
        data-brand-colour=""
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {api.dimensions.notch && (
          <div className={deviceFrameNotchVariants({ orientation })} aria-hidden="true" data-part="notch" />
        )}
        <div className={deviceFrameScreenClass} data-part="screen">
          {children}
        </div>
        {api.dimensions.homeIndicator && (
          <div className={deviceFrameIndicatorClass} aria-hidden="true" data-part="home-indicator" />
        )}
      </div>
    )
  },
)
