export interface ContentProtectionProps {
  /** Enable content protection. Default: true */
  enabled?: boolean
  /** Disable copy/cut. Default: true */
  disableCopy?: boolean
  /** Disable right-click context menu. Default: true */
  disableContextMenu?: boolean
  /** Watermark text overlay */
  watermarkText?: string
  /** Opacity of the watermark. Wins over `--rfr-content-protection-watermark-opacity`. */
  watermarkOpacity?: number
  /** Degrees by which the watermark's text is turned. Default: -45 */
  watermarkAngle?: number
  /** Whether the content is locked: blurred and out of reach. Default: false */
  isLocked?: boolean
  /** How strong the blur of locked content is, in px. 0 leaves it out. Default: 4 */
  blurSigma?: number
  /** Whether neither the pointer nor the keyboard reaches locked content. Default: true */
  absorbPointersWhenLocked?: boolean
}

export interface WatermarkConfig {
  text: string
  /** Opacity where no `--rfr-content-protection-watermark-opacity` is set. */
  opacity: number
  /** Degrees by which the text is turned. */
  angle: number
  /** Styles of the layer, where the props set what a custom property would. */
  style?: Record<string, string>
}

/** What a lock does to the content. */
export interface ContentLock {
  /** Whether the content can no longer be read, on the screen or with a screen reader. */
  blurred: boolean
  /** Whether the pointer and the keyboard are kept out of the content. */
  absorbing: boolean
  /** Styles of the content. */
  style?: Record<string, string>
}

/** One tile of the watermark's pattern, in units of its text size. */
export interface WatermarkTile {
  width: number
  height: number
  /** Where the text starts, from the tile's left edge and its top. The second row is half a tile further on. */
  texts: { x: number; y: number }[]
}

export interface ContentProtectionAPI {
  eventHandlers: {
    onCopy?: (e: { preventDefault(): void }) => void
    onCut?: (e: { preventDefault(): void }) => void
    onContextMenu?: (e: { preventDefault(): void }) => void
    onSelectStart?: (e: { preventDefault(): void }) => void
  }
  watermarkConfig: WatermarkConfig | null
  /** Null while the content is not locked. */
  lock: ContentLock | null
  /** Whether what is inside can be selected: only while nothing keeps it from being copied. */
  selectable: boolean
  dataAttributes: Record<string, string>
}

/** Wide scripts and emoji take a full square, and capitals more room than small letters. */
const FULL_WIDTH = /[\u1100-\u115F\u2E80-\uA4CF\uAC00-\uD7A3\uF900-\uFAFF\uFE30-\uFE4F\uFF00-\uFF60]|\p{Extended_Pictographic}/u
const WIDE = /[\p{Lu}\p{Nd}@%&—–mw]/u

/** An upper estimate of how wide a text is, in units of its size. No font is at hand where the markup is made. */
function estimateTextWidth(text: string): number {
  let width = 0
  for (const letter of text) width += FULL_WIDTH.test(letter) ? 1.3 : WIDE.test(letter) ? 0.8 : 0.6
  return width
}

/**
 * Lays the watermark out as a pattern of two rows, the second one moved by
 * half, so that no line through the content stays free of it. A tile is as
 * wide as its text, however long that is.
 */
export function getWatermarkTile(text: string): WatermarkTile {
  const width = Math.ceil(estimateTextWidth(text) + 4)
  const height = 8
  return {
    width,
    height,
    texts: [
      { x: 0, y: 2.5 },
      // The row that is moved leaves the tile on the right and comes back in from the left.
      { x: width / 2, y: 6.5 },
      { x: -width / 2, y: 6.5 },
    ],
  }
}

export function createContentProtection(
  props: ContentProtectionProps = {},
): ContentProtectionAPI {
  const {
    enabled = true,
    disableCopy = true,
    disableContextMenu = true,
    watermarkText,
    watermarkOpacity,
    watermarkAngle = -45,
    isLocked = false,
    blurSigma = 4,
    absorbPointersWhenLocked = true,
  } = props

  const eventHandlers: ContentProtectionAPI['eventHandlers'] = {}

  if (enabled) {
    if (disableCopy) {
      const prevent = (e: { preventDefault(): void }) => e.preventDefault()
      eventHandlers.onCopy = prevent
      eventHandlers.onCut = prevent
      eventHandlers.onSelectStart = prevent
    }
    if (disableContextMenu) {
      eventHandlers.onContextMenu = (e: { preventDefault(): void }) =>
        e.preventDefault()
    }
  }

  const watermarkConfig: WatermarkConfig | null = watermarkText
    ? {
        text: watermarkText,
        opacity: watermarkOpacity ?? 0.08,
        angle: watermarkAngle,
        ...(watermarkOpacity !== undefined && {
          style: { '--rfr-content-protection-watermark-opacity': String(watermarkOpacity) },
        }),
      }
    : null

  const blurred = blurSigma > 0
  const lock: ContentLock | null =
    enabled && isLocked
      ? {
          blurred,
          absorbing: absorbPointersWhenLocked,
          ...(blurred && { style: { filter: `blur(${blurSigma}px)` } }),
        }
      : null

  const dataAttributes: Record<string, string> = {}
  if (enabled) {
    dataAttributes['data-protected'] = 'true'
  }
  if (lock) {
    dataAttributes['data-locked'] = 'true'
  }

  return {
    eventHandlers,
    watermarkConfig,
    lock,
    selectable: !(enabled && disableCopy),
    dataAttributes,
  }
}
