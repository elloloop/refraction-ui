import type { Orientation } from '@refraction-ui/shared'

export interface ResizableLayoutProps {
  orientation?: Orientation
  /** Initial sizes as percentages (must sum to 100) */
  defaultSizes?: number[]
  /** Minimum size for each pane (percentage) */
  minSizes?: number[]
  /** Maximum size for each pane (percentage) */
  maxSizes?: number[]
  /** localStorage key for persisting sizes */
  persistKey?: string
}

/** What tells assistive technology where the line between two panes stands. */
export interface ResizableDividerAriaProps {
  role: 'separator'
  /** The direction of the line itself: upright between panes that are side by side. */
  'aria-orientation': Orientation
  /** The size of the pane before the divider, and how far that can go. */
  'aria-valuenow'?: number
  'aria-valuemin'?: number
  'aria-valuemax'?: number
}

/** The parts of a keyboard event that are read, from a browser or from React. */
export interface ResizeKeyEvent {
  key: string
  altKey?: boolean
  ctrlKey?: boolean
  metaKey?: boolean
}

export interface ResizableLayoutAPI {
  /** Current pane sizes as percentages */
  sizes: number[]
  /** Begin a resize operation at divider index */
  startResize: (index: number) => void
  /** Apply a delta (percentage) during resize */
  onResize: (delta: number) => void
  /** End the current resize operation */
  endResize: () => void
  /**
   * Move a divider with the keyboard: the arrow keys along the layout step it,
   * Home and End take it as far as it goes. Returns whether the key was one of them.
   */
  resizeWithKey: (index: number, event: ResizeKeyEvent, rtl?: boolean) => boolean
  /** ARIA attributes of the divider at an index, for the sizes of now */
  getDividerAriaProps: (index: number) => ResizableDividerAriaProps
  /** Generate CSS custom properties for pane sizes */
  getCSSVariables: () => Record<string, string>
  /** Current orientation */
  orientation: Orientation
}

/** How far one press of an arrow key moves a divider, in percent of the layout. */
const KEY_STEP = 5

/**
 * Clamp a value between min and max.
 */
function clamp(value: number, min: number, max: number): number {
  return Math.min(Math.max(value, min), max)
}

export function createResizableLayout(props: ResizableLayoutProps = {}): ResizableLayoutAPI {
  const {
    orientation = 'horizontal',
    defaultSizes = [50, 50],
    minSizes = [],
    maxSizes = [],
    persistKey,
  } = props

  const sizes = loadSizes(persistKey) ?? [...defaultSizes]
  let resizingIndex: number | null = null
  let sizesBeforeResize: number[] = []

  function loadSizes(key?: string): number[] | null {
    if (!key) return null
    try {
      if (typeof globalThis.localStorage !== 'undefined') {
        const stored = globalThis.localStorage.getItem(key)
        if (stored) {
          const parsed = JSON.parse(stored) as number[]
          if (Array.isArray(parsed) && parsed.length === defaultSizes.length) {
            return parsed
          }
        }
      }
    } catch {
      // localStorage not available or invalid data
    }
    return null
  }

  function saveSizes(key: string, values: number[]): void {
    try {
      if (typeof globalThis.localStorage !== 'undefined') {
        globalThis.localStorage.setItem(key, JSON.stringify(values))
      }
    } catch {
      // localStorage not available
    }
  }

  function getMinSize(index: number): number {
    return minSizes[index] ?? 0
  }

  function getMaxSize(index: number): number {
    return maxSizes[index] ?? 100
  }

  function startResize(index: number): void {
    resizingIndex = index
    sizesBeforeResize = [...sizes]
  }

  function onResize(delta: number): void {
    if (resizingIndex === null) return

    const i = resizingIndex
    const j = i + 1
    if (j >= sizes.length) return

    const totalAvailable = sizesBeforeResize[i] + sizesBeforeResize[j]

    // Compute new size for pane i
    let newSizeI = sizesBeforeResize[i] + delta
    newSizeI = clamp(newSizeI, getMinSize(i), getMaxSize(i))

    // Compute new size for pane j from remaining
    let newSizeJ = totalAvailable - newSizeI
    newSizeJ = clamp(newSizeJ, getMinSize(j), getMaxSize(j))

    // Re-adjust pane i if pane j was constrained
    newSizeI = totalAvailable - newSizeJ

    sizes[i] = newSizeI
    sizes[j] = newSizeJ
  }

  function endResize(): void {
    resizingIndex = null
    sizesBeforeResize = []
    if (persistKey) {
      saveSizes(persistKey, sizes)
    }
  }

  /** How small and how large the pane before a divider can get. */
  function getRange(index: number): { min: number; max: number } | null {
    if (sizes[index] === undefined || sizes[index + 1] === undefined) return null
    const total = sizes[index] + sizes[index + 1]
    return {
      min: Math.max(getMinSize(index), total - getMaxSize(index + 1)),
      max: Math.min(getMaxSize(index), total - getMinSize(index + 1)),
    }
  }

  function resizeWithKey(index: number, event: ResizeKeyEvent, rtl = false): boolean {
    // With one of these held the key belongs to the browser: Alt+Left goes back.
    if (event.altKey || event.ctrlKey || event.metaKey) return false
    const range = getRange(index)
    if (!range) return false

    const [less, more] =
      orientation === 'vertical'
        ? ['ArrowUp', 'ArrowDown']
        : rtl
          ? ['ArrowRight', 'ArrowLeft']
          : ['ArrowLeft', 'ArrowRight']
    const deltas: Record<string, number | undefined> = {
      [less]: -KEY_STEP,
      [more]: KEY_STEP,
      Home: range.min - sizes[index],
      End: range.max - sizes[index],
    }
    const delta = deltas[event.key]
    if (delta === undefined) return false

    startResize(index)
    onResize(delta)
    endResize()
    return true
  }

  function getDividerAriaProps(index: number): ResizableDividerAriaProps {
    const line = {
      role: 'separator',
      'aria-orientation': orientation === 'horizontal' ? 'vertical' : 'horizontal',
    } as const
    const range = getRange(index)
    if (!range) return line
    return {
      ...line,
      'aria-valuenow': Math.round(sizes[index]),
      'aria-valuemin': Math.round(range.min),
      'aria-valuemax': Math.round(range.max),
    }
  }

  function getCSSVariables(): Record<string, string> {
    const vars: Record<string, string> = {}
    for (let i = 0; i < sizes.length; i++) {
      vars[`--rfr-pane-${i}-size`] = `${sizes[i]}%`
    }
    return vars
  }

  return {
    sizes,
    startResize,
    onResize,
    endResize,
    resizeWithKey,
    getDividerAriaProps,
    getCSSVariables,
    orientation,
  }
}
