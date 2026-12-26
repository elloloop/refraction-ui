export {
  DeviceFrame,
  type DeviceFrameProps,
} from './device-frame.js'

// Re-export headless types for convenience
export {
  type DeviceFrameProps as CoreDeviceFrameProps,
  type DeviceFrameAPI,
  type DeviceDimensions,
  type DeviceType,
  type DeviceOrientation,
  deviceFrameTokens,
  deviceFrameVariants,
  deviceFrameNotchVariants,
} from '@refraction-ui/device-frame'
