import type { Orientation } from '@refraction-ui/shared'

/** A length along a layout: a number or `'30%'` is a share of it, `'280px'` is fixed. */
export type ResizablePaneSize = number | `${number}%` | `${number}px`

/** How one pane of a layout is sized. What is left out has no limit and does not collapse. */
export interface ResizablePaneOptions {
  /**
   * The size it starts with. A pane in px keeps its px when the layout gets
   * wider or narrower; the others share what is left in the ratio of their
   * percentages. Without one it takes its part of what the others leave.
   */
  defaultSize?: ResizablePaneSize
  /** The smallest it can be */
  minSize?: ResizablePaneSize
  /** The largest it can be */
  maxSize?: ResizablePaneSize
  /**
   * Whether it closes when a divider is dragged below half of its smallest
   * size, and with the Enter key on that divider. It opens with the size it had.
   */
  collapsible?: boolean
  /** What stays of it when it is closed, such as a strip of icons (default 0) */
  collapsedSize?: ResizablePaneSize
}

export interface ResizableLayoutProps {
  orientation?: Orientation
  /** Initial sizes as percentages (must sum to 100) */
  defaultSizes?: number[]
  /** Minimum size for each pane (percentage) */
  minSizes?: number[]
  /** Maximum size for each pane (percentage) */
  maxSizes?: number[]
  /**
   * Sizes in px, and panes that collapse: one entry for each pane, in their
   * order. What an entry sets goes before the three lists of percentages.
   */
  panes?: ResizablePaneOptions[]
  /**
   * How many panes there are, where that is known. Without sizes for that many
   * they share the room equally.
   */
  paneCount?: number
  /** The panes that are closed at first, one entry for each pane */
  defaultCollapsed?: boolean[]
  /** localStorage key for persisting sizes, and which panes are closed */
  persistKey?: string
  /** What a divider is called for a screen reader (default 'Resize') */
  dividerLabel?: string
}

/** What tells assistive technology where the line between two panes stands. */
export interface ResizableDividerAriaProps {
  role: 'separator'
  /** The direction of the line itself: upright between panes that are side by side. */
  'aria-orientation': Orientation
  /** The size of the pane before the divider in percent, and how far that can go. */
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
  repeat?: boolean
}

/** The inline style that gives a pane its place. An empty value takes a property away again. */
export interface ResizablePaneStyle {
  flexBasis: string
  flexGrow: number
  flexShrink: number
  minWidth?: string
  maxWidth?: string
  minHeight?: string
  maxHeight?: string
  visibility?: 'hidden' | ''
}

export interface ResizableLayoutAPI {
  /**
   * Current pane sizes: px for a pane whose size is in px, and for the others
   * percentages of the room that those leave. A closed pane has 0.
   */
  sizes: number[]
  /** Which panes are closed */
  collapsed: boolean[]
  /** Begin a resize operation at divider index */
  startResize: (index: number) => void
  /** Apply a delta (percentage) during resize */
  onResize: (delta: number) => void
  /** End the current resize operation */
  endResize: () => void
  /**
   * Move a divider with the keyboard: the arrow keys along the layout step it,
   * Home and End take it as far as it goes, and Enter closes or opens the pane
   * beside it that can collapse. Returns whether the key was one of them.
   */
  resizeWithKey: (index: number, event: ResizeKeyEvent, rtl?: boolean) => boolean
  /** Close and open panes: one entry for each pane. Returns whether anything changed. */
  setCollapsed: (collapsed: readonly boolean[]) => boolean
  /** Close one pane, or open it again. Returns false for a pane that does not collapse. */
  toggleCollapsed: (index: number) => boolean
  /**
   * Whether a size is given in px. Then the layout has to know how long its
   * panes are drawn: give `measure` the result of `getPaneLengths` before a
   * drag or a key, and whenever that changes.
   */
  needsMeasuring: boolean
  /** Take in how long each pane is drawn, in px */
  measure: (lengths: number[]) => void
  /** ARIA attributes of the divider at an index, for the sizes of now */
  getDividerAriaProps: (index: number) => ResizableDividerAriaProps
  /** Inline style of the pane at an index, for the sizes of now */
  getPaneStyle: (index: number) => ResizablePaneStyle
  /** Generate CSS custom properties for pane sizes */
  getCSSVariables: () => Record<string, string>
  /** Current orientation */
  orientation: Orientation
  /** What a divider is called for a screen reader */
  dividerLabel: string
}

/** How far one press of an arrow key moves a divider, in percent of the layout. */
const KEY_STEP = 5

interface Length {
  value: number
  px: boolean
}

interface Pane {
  size: Length
  min: Length
  max?: Length
  collapsible: boolean
  /** What is left of it when it is closed. */
  rail: Length
}

/** What a layout remembers under its `persistKey` when a list of percentages is not enough. */
interface Kept {
  sizes: number[]
  open: number[]
  collapsed: boolean[]
  px: boolean[]
}

/**
 * Clamp a value between min and max.
 */
function clamp(value: number, min: number, max: number): number {
  return Math.min(Math.max(value, min), max)
}

const sum = (values: number[]): number => values.reduce((total, value) => total + value, 0)

/** Without the tail of digits that dividing leaves behind. */
const round = (value: number): number => Math.round(value * 1000) / 1000

const toLength = (size: ResizablePaneSize): Length => ({
  value: typeof size === 'number' ? size : Number.parseFloat(size) || 0,
  px: typeof size === 'string' && size.endsWith('px'),
})

const toCSS = ({ value, px }: Length): string => `${value}${px ? 'px' : '%'}`

function readPanes({ defaultSizes, minSizes = [], maxSizes = [], panes = [], paneCount }: ResizableLayoutProps): Pane[] {
  // A list of sizes for another number of panes says nothing about these.
  const fits = !paneCount || defaultSizes?.length === paneCount
  const listed = (fits ? defaultSizes : undefined) ?? (panes.length > 0 || paneCount ? [] : [50, 50])
  const sizes = Array.from({ length: Math.max(listed.length, panes.length, paneCount ?? 0) }, (_, index) => {
    const size = panes[index]?.defaultSize ?? listed[index]
    return size === undefined ? undefined : toLength(size)
  })
  const given = sum(sizes.map((size) => (size && !size.px ? size.value : 0)))
  const without = sizes.filter((size) => !size).length

  return sizes.map((size, index) => {
    const { minSize, maxSize, collapsible = false, collapsedSize = 0 } = panes[index] ?? {}
    const max = maxSize ?? maxSizes[index]
    return {
      size: size ?? { value: Math.max(0, 100 - given) / without, px: false },
      min: toLength(minSize ?? minSizes[index] ?? 0),
      max: max === undefined ? undefined : toLength(max),
      collapsible,
      rail: toLength(collapsedSize),
    }
  })
}

function readKept(key: string, panes: Pane[]): Kept | null {
  const isList = (value: unknown, type: 'number' | 'boolean'): boolean =>
    Array.isArray(value) && value.length === panes.length && value.every((entry) => typeof entry === type)
  try {
    const parsed = JSON.parse(globalThis.localStorage?.getItem(key) ?? 'null') as Kept | number[] | null
    if (Array.isArray(parsed)) {
      // Percentages say nothing about a pane that is measured in px by now.
      if (!isList(parsed, 'number') || panes.some((pane) => pane.size.px)) return null
      return { sizes: parsed, open: parsed, collapsed: panes.map(() => false), px: [] }
    }
    if (!parsed || !isList(parsed.sizes, 'number') || !isList(parsed.open, 'number')) return null
    if (!isList(parsed.collapsed, 'boolean') || !panes.every((pane, index) => parsed.px?.[index] === pane.size.px)) return null
    return { ...parsed, collapsed: parsed.collapsed.map((closed, index) => closed && panes[index].collapsible) }
  } catch {
    // localStorage not available or invalid data
    return null
  }
}

/**
 * How long each pane of a layout is drawn, in px, by its place in the layout.
 * `layout` is the element that the panes stand in.
 */
export function getPaneLengths(layout: Element, orientation: Orientation): number[] {
  const lengths: number[] = []
  for (const child of Array.from(layout.children)) {
    const index = child.getAttribute('data-pane-index') ?? child.getAttribute('data-rfr-pane-index')
    if (index === null) continue
    const box = child.getBoundingClientRect()
    lengths[Number(index)] = orientation === 'horizontal' ? box.width : box.height
  }
  return Array.from(lengths, (length) => length ?? 0)
}

export function createResizableLayout(props: ResizableLayoutProps = {}): ResizableLayoutAPI {
  const { orientation = 'horizontal', defaultCollapsed = [], persistKey, dividerLabel = 'Resize' } = props

  const panes = readPanes(props)
  const isPx = (index: number): boolean => panes[index].size.px
  const hasPx = panes.some((pane) => pane.size.px)
  const needsMeasuring =
    hasPx || panes.some(({ min, max, collapsible, rail }) => min.px || max?.px || (collapsible && rail.px))

  const kept = persistKey ? readKept(persistKey, panes) : null
  const sizes = kept ? [...kept.sizes] : panes.map((pane) => pane.size.value)
  const collapsed = kept ? [...kept.collapsed] : panes.map(() => false)
  /** The size with which a closed pane opens again. */
  let open = kept ? [...kept.open] : [...sizes]
  /** How long the panes are drawn; only known, and only needed, with a size in px. */
  let lengths: number[] | null = null
  let resizing: { index: number; from: number[]; sizes: number[]; collapsed: boolean[]; open: number[] } | null = null

  function save(): void {
    if (!persistKey) return
    const value: Kept | number[] =
      hasPx || collapsed.includes(true) ? { sizes, open, collapsed, px: panes.map((_, index) => isPx(index)) } : sizes
    try {
      globalThis.localStorage?.setItem(persistKey, JSON.stringify(value))
    } catch {
      // localStorage not available
    }
  }

  // Lengths are compared in px once the panes are measured, and in percent of
  // the layout until then. A layout without px never leaves its percentages.

  const getRoom = (): number => (lengths ? sum(lengths) : 100)

  function toReal({ value, px }: Length, unknown = 0): number {
    if (!lengths) return px ? unknown : value
    return px ? value : (value / 100) * getRoom()
  }

  const getRail = (index: number): number => toReal(panes[index].rail)

  function getMinSize(index: number): number {
    const min = toReal(panes[index].min)
    return panes[index].collapsible ? Math.max(min, getRail(index)) : min
  }

  function getMaxSize(index: number): number {
    const { max } = panes[index]
    return max ? toReal(max, 100) : getRoom()
  }

  function getDrawn(): number[] {
    if (lengths) return [...lengths]
    const rails = sum(collapsed.map((closed, index) => (closed ? getRail(index) : 0)))
    return sizes.map((size, index) => (collapsed[index] ? getRail(index) : rails ? (size * (100 - rails)) / 100 : size))
  }

  function startResize(index: number): void {
    resizing = { index, from: getDrawn(), sizes: [...sizes], collapsed: [...collapsed], open: [...open] }
  }

  function onResize(delta: number): void {
    if (resizing === null || (needsMeasuring && !lengths)) return

    const { index: i, from, ...before } = resizing
    const j = i + 1
    if (j >= panes.length) return

    const total = from[i] + from[j]
    const wanted = from[i] + (lengths ? (delta / 100) * getRoom() : delta)

    // A pane that collapses does so below the middle between its smallest size
    // and what is left of it, unless the other one cannot take its room.
    const closes = (pane: number, size: number, other: number): boolean =>
      panes[pane].collapsible &&
      (size <= getRail(pane) + 0.01 || size < (getMinSize(pane) + getRail(pane)) / 2) &&
      total - getRail(pane) <= getMaxSize(other)
    const first = closes(i, wanted, j)
    const second = !first && closes(j, total - wanted, i)

    let size: number
    if (first) size = getRail(i)
    else if (second) size = total - getRail(j)
    else {
      size = clamp(wanted, getMinSize(i), getMaxSize(i))
      // What pane j cannot take stays with pane i.
      size = total - clamp(total - size, getMinSize(j), getMaxSize(j))
    }

    const drawn = [...from]
    drawn[i] = size
    drawn[j] = total - size
    open = [...before.open]
    for (const [pane, closed] of [
      [i, first],
      [j, second],
    ] as const) {
      collapsed[pane] = closed
      if (closed && !before.collapsed[pane]) open[pane] = before.sizes[pane]
    }
    if (lengths) lengths = drawn

    const isShared = (index: number): boolean => !isPx(index) && !collapsed[index]
    const shared = lengths || collapsed.includes(true) ? sum(drawn.filter((_, index) => isShared(index))) : 100
    drawn.forEach((length, index) => {
      if (collapsed[index]) sizes[index] = 0
      else if (isPx(index)) sizes[index] = round(length)
      else sizes[index] = shared === 100 ? length : shared ? round((length / shared) * 100) : 0
    })
  }

  function endResize(): void {
    resizing = null
    save()
  }

  /**
   * Who takes the room of a pane in percent, and gives it back: the open one
   * beside it, or else all the others in percent.
   */
  function getSharers(index: number): number[] {
    const isShared = (other: number): boolean => other !== index && panes[other]?.size.px === false && !collapsed[other]
    const beside = [index + 1, index - 1].find(isShared)
    return beside === undefined ? [...panes.keys()].filter(isShared) : [beside]
  }

  function share(among: number[], amount: number): void {
    const total = sum(among.map((index) => sizes[index]))
    for (const index of among) sizes[index] = round(sizes[index] + amount * (total ? sizes[index] / total : 1 / among.length))
  }

  function changeCollapsed(next: readonly boolean[]): boolean {
    let changed = false
    panes.forEach((pane, index) => {
      const closed = pane.collapsible && (next[index] ?? false)
      if (closed === collapsed[index]) return
      changed = true
      const among = isPx(index) ? [] : getSharers(index)
      if (closed) {
        open[index] = sizes[index]
        share(among, sizes[index])
        sizes[index] = 0
      } else if (isPx(index)) {
        sizes[index] = open[index]
      } else if (among.length === 0) {
        sizes[index] = 100
      } else {
        const inPercent = (length: number): number => (length / getRoom()) * 100
        const given = sum(among.map((other) => sizes[other]))
        const spare = given - sum(among.map((other) => inPercent(getMinSize(other))))
        sizes[index] = clamp(Math.min(open[index], spare), Math.min(inPercent(getMinSize(index)), given), given)
        share(among, -sizes[index])
      }
      collapsed[index] = closed
    })
    // Until the panes are measured as they are drawn now.
    if (changed && lengths) lengths = placeIn(getRoom())
    return changed
  }

  /** How long the panes will be in that much room, limits aside. */
  function placeIn(room: number): number[] {
    const fixed = panes.map((_, index) => (collapsed[index] ? getRail(index) : isPx(index) ? sizes[index] : 0))
    const rest = room - sum(fixed)
    return panes.map((_, index) => {
      if (!isPx(index) && !collapsed[index]) return (rest * sizes[index]) / 100
      return isLastOpen(index) ? fixed[index] + rest : fixed[index]
    })
  }

  function setCollapsed(next: readonly boolean[]): boolean {
    const changed = changeCollapsed(next)
    if (changed) save()
    return changed
  }

  const toggleCollapsed = (index: number): boolean =>
    setCollapsed(collapsed.map((closed, other) => (other === index ? !closed : closed)))

  /** How small and how large the pane before a divider can get. */
  function getRange(index: number): { now: number; min: number; max: number } | null {
    if (!panes[index] || !panes[index + 1] || (needsMeasuring && !lengths)) return null
    const drawn = getDrawn()
    const total = drawn[index] + drawn[index + 1]
    const getLeast = (pane: number): number => (panes[pane].collapsible ? getRail(pane) : getMinSize(pane))
    return {
      now: drawn[index],
      min: Math.max(getLeast(index), total - getMaxSize(index + 1)),
      max: Math.min(getMaxSize(index), total - getLeast(index + 1)),
    }
  }

  function resizeWithKey(index: number, event: ResizeKeyEvent, rtl = false): boolean {
    // With one of these held the key belongs to the browser: Alt+Left goes back.
    if (event.altKey || event.ctrlKey || event.metaKey) return false
    if (!panes[index] || !panes[index + 1]) return false
    if (event.key === 'Enter') {
      // Held down it would open and close the pane over and over.
      if (event.repeat) return false
      const pane = [index, index + 1].find((side) => panes[side].collapsible)
      return pane !== undefined && toggleCollapsed(pane)
    }

    const [less, more] =
      orientation === 'vertical'
        ? ['ArrowUp', 'ArrowDown']
        : rtl
          ? ['ArrowRight', 'ArrowLeft']
          : ['ArrowLeft', 'ArrowRight']
    // Away from a closed pane opens it: one step would be too short for that.
    if (event.key === more && collapsed[index]) return toggleCollapsed(index)
    if (event.key === less && collapsed[index + 1]) return toggleCollapsed(index + 1)

    const range = getRange(index)
    if (!range) return false
    const toPercent = (length: number): number => (lengths ? (length / getRoom()) * 100 : length)
    const deltas: Record<string, number | undefined> = {
      [less]: -KEY_STEP,
      [more]: KEY_STEP,
      Home: toPercent(range.min - range.now),
      End: toPercent(range.max - range.now),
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
    const toPercent = (length: number): number => Math.round(lengths ? (length / (getRoom() || 1)) * 100 : length)
    return {
      ...line,
      'aria-valuenow': toPercent(range.now),
      'aria-valuemin': toPercent(range.min),
      'aria-valuemax': toPercent(range.max),
    }
  }

  function getPaneStyle(index: number): ResizablePaneStyle {
    const pane = panes[index]
    // A pane that no size was given for.
    if (!pane) return { flexBasis: '50%', flexGrow: 0, flexShrink: 1 }

    const closed = collapsed[index]
    const style: ResizablePaneStyle = closed
      ? { flexBasis: toCSS(pane.rail), flexGrow: 0, flexShrink: 0 }
      : pane.size.px
        ? { flexBasis: `${sizes[index]}px`, flexGrow: isLastOpen(index) ? 1 : 0, flexShrink: 1 }
        : // In percent of the layout they would push the panes in px aside.
          { flexBasis: hasPx ? '0px' : `${sizes[index]}%`, flexGrow: sizes[index], flexShrink: 1 }

    // A limit counts while nothing is dragged too, where the layout can get
    // too narrow for it: not between percentages, which stay in their ratio.
    const holds = (limit?: Length): limit is Length => limit !== undefined && (limit.px || pane.size.px)
    const [least, most] = orientation === 'horizontal' ? (['minWidth', 'maxWidth'] as const) : (['minHeight', 'maxHeight'] as const)
    if (holds(pane.min) && pane.min.value > 0) style[least] = closed ? '' : toCSS(pane.min)
    if (holds(pane.max)) style[most] = closed ? '' : toCSS(pane.max)
    // Nobody tabs into what has no room.
    if (pane.collapsible) style.visibility = closed && pane.rail.value === 0 ? 'hidden' : ''
    return style
  }

  /** Where every open pane is in px, the last one takes what is left over. */
  function isLastOpen(index: number): boolean {
    const others = panes.map((_, other) => other).filter((other) => !collapsed[other])
    return others.every((other) => isPx(other)) && others[others.length - 1] === index
  }

  function getCSSVariables(): Record<string, string> {
    const vars: Record<string, string> = {}
    panes.forEach(({ rail, size }, i) => {
      vars[`--rfr-pane-${i}-size`] = toCSS(collapsed[i] ? rail : { value: sizes[i], px: size.px })
    })
    return vars
  }

  if (!kept) changeCollapsed(defaultCollapsed)

  return {
    sizes,
    collapsed,
    startResize,
    onResize,
    endResize,
    resizeWithKey,
    setCollapsed,
    toggleCollapsed,
    needsMeasuring,
    measure: (drawn) => {
      if (needsMeasuring && sum(drawn) > 0) lengths = panes.map((_, index) => drawn[index] ?? 0)
    },
    getDividerAriaProps,
    getPaneStyle,
    getCSSVariables,
    orientation,
    dividerLabel,
  }
}
