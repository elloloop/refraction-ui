import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a device frame reads. */
export const deviceFrameTokens: TokenContract = {
  name: 'device-frame',
  tokens: {
    scale: { variable: '--rfr-device-frame-scale', fallback: '1', description: 'How large the device is drawn, with everything on its screen: 0.5 is half its size' },
    border: { variable: '--rfr-device-frame-border', fallback: 'black', description: 'The body of the device around the screen, and the notch' },
    'border-width': { variable: '--rfr-device-frame-border-width', fallback: '6px', description: 'How wide the body is around the screen, 6px for an iPhone. The next three are for one of the others' },
    'border-width-ipad': { variable: '--rfr-device-frame-border-width-ipad', fallback: 'var(--rfr-device-frame-border-width,6px)', description: 'The same of an iPad alone' },
    'border-width-android-phone': { variable: '--rfr-device-frame-border-width-android-phone', fallback: 'var(--rfr-device-frame-border-width,4px)', description: 'The same of an Android phone alone' },
    'border-width-android-tablet': { variable: '--rfr-device-frame-border-width-android-tablet', fallback: 'var(--rfr-device-frame-border-width,4px)', description: 'The same of an Android tablet alone' },
    radius: { variable: '--rfr-device-frame-radius', fallback: '44px', description: 'Corners, 44px for an iPhone. The next three are for one of the others' },
    'radius-ipad': { variable: '--rfr-device-frame-radius-ipad', fallback: 'var(--rfr-device-frame-radius,18px)', description: 'Corners of an iPad alone' },
    'radius-android-phone': { variable: '--rfr-device-frame-radius-android-phone', fallback: 'var(--rfr-device-frame-radius,24px)', description: 'Corners of an Android phone alone' },
    'radius-android-tablet': { variable: '--rfr-device-frame-radius-android-tablet', fallback: 'var(--rfr-device-frame-radius,16px)', description: 'Corners of an Android tablet alone' },
    edge: { variable: '--rfr-device-frame-edge', fallback: 'hsl(var(--foreground)/0.2)', description: 'The line around the body that tells it from a dark page. It is a pixel wide at any scale' },
    shadow: { variable: '--rfr-device-frame-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow under the device' },
    bg: { variable: '--rfr-device-frame-bg', fallback: 'hsl(var(--background))', description: 'Screen' },
    fg: { variable: '--rfr-device-frame-fg', fallback: 'hsl(var(--foreground))', description: 'Text on the screen' },
    'indicator-bg': { variable: '--rfr-device-frame-indicator-bg', fallback: 'hsl(var(--foreground)/0.4)', description: 'Bar at the foot of the screen' },
  },
}

/** The body. A device is black in every theme, and as large as a real one. */
export const deviceFrameVariants = cva({
  base: 'relative box-border shrink-0 overflow-hidden border-solid bg-[var(--rfr-device-frame-border,black)] border-[color:var(--rfr-device-frame-border,black)] [zoom:var(--rfr-device-frame-scale,1)] [box-shadow:var(--rfr-device-frame-shadow,var(--shadow-lg))] [outline:calc(1px/var(--rfr-device-frame-scale,1))_solid_var(--rfr-device-frame-edge,hsl(var(--foreground)/0.2))]',
  variants: {
    device: {
      iphone:
        'rounded-[var(--rfr-device-frame-radius,44px)] border-[length:var(--rfr-device-frame-border-width,6px)]',
      ipad: 'rounded-[var(--rfr-device-frame-radius-ipad,var(--rfr-device-frame-radius,18px))] border-[length:var(--rfr-device-frame-border-width-ipad,var(--rfr-device-frame-border-width,6px))]',
      'android-phone':
        'rounded-[var(--rfr-device-frame-radius-android-phone,var(--rfr-device-frame-radius,24px))] border-[length:var(--rfr-device-frame-border-width-android-phone,var(--rfr-device-frame-border-width,4px))]',
      'android-tablet':
        'rounded-[var(--rfr-device-frame-radius-android-tablet,var(--rfr-device-frame-radius,16px))] border-[length:var(--rfr-device-frame-border-width-android-tablet,var(--rfr-device-frame-border-width,4px))]',
    },
    orientation: {
      portrait: '',
      landscape: '',
    },
  },
  defaultVariants: {
    device: 'iphone',
    orientation: 'portrait',
  },
})

/** The screen. */
export const deviceFrameScreenClass =
  'relative h-full w-full overflow-hidden bg-[var(--rfr-device-frame-bg,hsl(var(--background)))] text-[color:var(--rfr-device-frame-fg,hsl(var(--foreground)))]'

/** The notch, part of the body. It stays at the head of a phone that is turned. */
export const deviceFrameNotchVariants = cva({
  base: 'pointer-events-none absolute z-10 bg-[var(--rfr-device-frame-border,black)]',
  variants: {
    orientation: {
      // token-check: allow the corners of a notch belong to the device, not to a theme
      portrait: 'left-1/2 top-0 h-[30px] w-[40%] -translate-x-1/2 rounded-b-[16px]',
      // token-check: allow the corners of a notch belong to the device, not to a theme
      landscape: 'left-0 top-1/2 h-[40%] w-[30px] -translate-y-1/2 rounded-r-[16px]',
    },
  },
  defaultVariants: {
    orientation: 'portrait',
  },
})

/** The bar one swipes up from, at the foot of the screen however it is held. */
export const deviceFrameIndicatorClass =
  'pointer-events-none absolute bottom-2 left-1/2 z-10 h-[5px] w-[35%] -translate-x-1/2 rounded-full bg-[var(--rfr-device-frame-indicator-bg,hsl(var(--foreground)/0.4))]'
