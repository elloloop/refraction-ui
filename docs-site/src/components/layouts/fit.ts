/** The windows a screen is shown in, in the pixels it is laid out in. */
export const devices = {
  desktop: { name: 'Desktop', width: 1280, height: 800 },
  phone: { name: 'Phone', width: 390, height: 800 },
} as const

export type Device = keyof typeof devices

/** The bar on top of the window, and the edge around the phone. */
export const BAR = 36
export const EDGE = 8

/** Below this a stage is as wide as the phone it is seen on. */
export const NARROW = 640

export interface Fit {
  /** What the screen is laid out in, and how large it is drawn. */
  width: number
  height: number
  scale: number
  /** The room it needs on the stage. */
  stage: number
}

/** The largest a window can be drawn on a stage of this width. */
export function fit(device: Device, room: number): Fit {
  const narrow = room < NARROW
  const margin = narrow ? 8 : 32
  const desktop = devices.desktop
  const desktopScale = Math.min(1, (room - margin * 2) / desktop.width)
  const desktopHeight = desktop.height * desktopScale + BAR
  if (device === 'desktop') {
    return { width: desktop.width, height: desktop.height, scale: desktopScale, stage: desktopHeight + margin * 2 }
  }
  const { width } = devices.phone
  // A shorter one on a phone, so that there is some page left to scroll by.
  const height = narrow ? 700 : devices.phone.height
  const scale = narrow
    ? Math.min(1, (room - (margin + EDGE) * 2) / width)
    : // As tall as the window beside it, so that nothing below moves, and never too small to read.
      Math.min(1, Math.max(0.75, (desktopHeight - EDGE * 2) / height))
  return { width, height, scale, stage: height * scale + (EDGE + margin) * 2 }
}

/** The same before the width is known, for each side of `NARROW`, so that the page does not move. */
export const stageHeight = {
  narrow: 'min(calc(179.487cqw - 25.44px), 732px)',
  roomy: 'min(calc(62.5cqw + 60px), 900px)',
}
