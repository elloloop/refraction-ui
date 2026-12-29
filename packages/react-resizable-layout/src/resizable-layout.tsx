import * as React from 'react'
import {
  createResizableLayout,
  getPaneLengths,
  resizableLayoutVariants,
  resizableDividerVariants,
  resizablePaneVariants,
  type ResizableLayoutAPI,
  type ResizablePaneOptions,
} from '@refraction-ui/resizable-layout'
import { cn, devWarn } from '@refraction-ui/shared'
import type { Orientation } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

/** What the panes and dividers draw: the sizes themselves are in `api`, which stays the same object. */
interface ResizableLayoutContextValue {
  api: ResizableLayoutAPI
  orientation: Orientation
  /** Draws a change of `api` and tells about it, given which panes were closed before it. */
  onChange: (collapsedBefore: readonly boolean[]) => void
}

const ResizableLayoutContext = React.createContext<ResizableLayoutContextValue | null>(null)

function useResizableLayoutContext(): ResizableLayoutContextValue {
  const ctx = React.useContext(ResizableLayoutContext)
  if (!ctx) {
    devWarn(
      'react-resizable-layout/compound-outside-provider',
      'A Resizable compound component was rendered outside of <ResizableLayout>. Wrap it in <ResizableLayout>.',
    )
    throw new Error('Resizable compound components must be used within <ResizableLayout>')
  }
  return ctx
}

/* ------------------------------------------------------------------ */
/*  ResizableLayout (root)                                             */
/* ------------------------------------------------------------------ */

/** Before the first paint in the browser; on the server a layout effect only gives a warning. */
const useIsomorphicLayoutEffect = typeof window === 'undefined' ? React.useEffect : React.useLayoutEffect

export interface ResizableLayoutProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'defaultValue'> {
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
  /** Which panes are closed, one entry for each pane, when the page keeps track of it itself */
  collapsed?: boolean[]
  /** The panes that are closed at first */
  defaultCollapsed?: boolean[]
  /** Called when a pane was closed or opened: by its divider, or with the Enter key on it */
  onCollapsedChange?: (collapsed: boolean[]) => void
  /** localStorage key for persisting sizes, and which panes are closed */
  persistKey?: string
  /**
   * Called with the new sizes whenever a divider moves: px for a pane whose size
   * is in px, percentages for the others, and 0 for a closed one.
   */
  onSizesChange?: (sizes: number[]) => void
  /**
   * What a divider is called for a screen reader. Give a divider an `aria-label`
   * of its own when there are several.
   * @default 'Resize'
   */
  dividerLabel?: string
}

const isSame = (one: readonly boolean[], other: readonly boolean[]) =>
  one.every((closed, index) => closed === (other[index] ?? false))

/**
 * How many panes stand in a layout, where that can be told: an element of
 * another kind may draw a pane of its own, and then the number is not known.
 */
function countPanes(children: React.ReactNode): number | undefined {
  const elements = React.Children.toArray(children).filter(React.isValidElement)
  const panes = elements.filter((child) => child.type === ResizablePane).length
  const dividers = elements.filter((child) => child.type === ResizableDivider).length
  return panes + dividers === elements.length ? panes || undefined : undefined
}

/**
 * ResizableLayout — flex container with resizable panes separated by draggable dividers.
 * Uses pointer events for cross-platform drag support.
 */
export const ResizableLayout = React.forwardRef<HTMLDivElement, ResizableLayoutProps>(
  function ResizableLayout(
    {
      orientation = 'horizontal',
      defaultSizes,
      minSizes,
      maxSizes,
      panes,
      collapsed,
      defaultCollapsed,
      onCollapsedChange,
      persistKey,
      onSizesChange,
      dividerLabel,
      className,
      style,
      children,
      ...props
    },
    ref,
  ) {
    const options = {
      orientation,
      defaultSizes,
      minSizes,
      maxSizes,
      panes,
      paneCount: countPanes(children),
      defaultCollapsed: collapsed ?? defaultCollapsed,
      dividerLabel,
    }
    const [api, setApi] = React.useState<ResizableLayoutAPI>(() => createResizableLayout(options))
    /** Goes up with every change of `api`, which keeps its sizes in place. */
    const [version, draw] = React.useReducer((count: number) => count + 1, 0)
    const ownRef = React.useRef<HTMLDivElement | null>(null)
    const setRef = React.useCallback(
      (node: HTMLDivElement | null) => {
        ownRef.current = node
        if (typeof ref === 'function') ref(node)
        else if (ref) ref.current = node
      },
      [ref],
    )

    // The server does not know what this browser remembers, so the first render
    // is the same in both and the remembered sizes come right after it.
    useIsomorphicLayoutEffect(() => {
      if (!persistKey) return
      setApi(createResizableLayout({ ...options, persistKey }))
      // The other options count only when a layout is made, as they do without a key.
    }, [persistKey])

    // Also after a drag that the page did not go along with.
    useIsomorphicLayoutEffect(() => {
      if (collapsed && api.setCollapsed(collapsed)) draw()
    }, [api, collapsed, version])

    // A size in px says nothing about percentages until the panes are drawn.
    useIsomorphicLayoutEffect(() => {
      const layout = ownRef.current
      if (!layout || !api.needsMeasuring) return
      let known = ''
      const measure = () => {
        const lengths = getPaneLengths(layout, api.orientation)
        if (lengths.join() === known) return
        known = lengths.join()
        api.measure(lengths)
        draw()
      }
      measure()
      if (typeof ResizeObserver === 'undefined') return
      const observer = new ResizeObserver(measure)
      for (const child of Array.from(layout.children)) observer.observe(child)
      return () => observer.disconnect()
    }, [api, React.Children.toArray(children).length])

    const onChange = React.useCallback(
      (collapsedBefore: readonly boolean[]) => {
        draw()
        onSizesChange?.([...api.sizes])
        if (!isSame(api.collapsed, collapsedBefore)) onCollapsedChange?.([...api.collapsed])
      },
      [api, onSizesChange, onCollapsedChange],
    )

    const contextValue = React.useMemo<ResizableLayoutContextValue>(
      () => ({ api, orientation, onChange }),
      // `version` stands for what `api` holds.
      [api, orientation, onChange, version],
    )

    return (
      <ResizableLayoutContext.Provider value={contextValue}>
        <div
          ref={setRef}
          className={cn(resizableLayoutVariants({ orientation }), className)}
          style={{ ...api.getCSSVariables(), ...style }}
          data-orientation={orientation}
          {...props}
        >
          {children}
        </div>
      </ResizableLayoutContext.Provider>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  ResizablePane                                                      */
/* ------------------------------------------------------------------ */

export interface ResizablePaneProps extends React.HTMLAttributes<HTMLDivElement> {
  /** Zero-based index of this pane (order in the layout) */
  index: number
}

/**
 * ResizablePane — a single pane. Its layout gives it its size; a closed one has
 * `data-collapsed`, for what is drawn differently in the strip that is left.
 */
export const ResizablePane = React.forwardRef<HTMLDivElement, ResizablePaneProps>(
  function ResizablePane({ index, className, style, children, ...props }, ref) {
    const { api, orientation } = useResizableLayoutContext()

    return (
      <div
        ref={ref}
        className={cn(resizablePaneVariants({ orientation }), className)}
        style={{ ...(api.getPaneStyle(index) as React.CSSProperties), ...style }}
        data-pane-index={index}
        data-collapsed={api.collapsed[index] || undefined}
        {...props}
      >
        {children}
      </div>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  ResizableDivider                                                   */
/* ------------------------------------------------------------------ */

export interface ResizableDividerProps extends React.HTMLAttributes<HTMLDivElement> {
  /** Index of the divider (between pane[index] and pane[index+1]) */
  index: number
}

/**
 * ResizableDivider — draggable handle between two panes.
 * Uses pointer events for cross-platform drag support (mouse + touch).
 * With the keyboard, the arrow keys step it, Home and End take it to its limits,
 * and Enter closes or opens a pane beside it that can collapse.
 */
export const ResizableDivider = React.forwardRef<HTMLDivElement, ResizableDividerProps>(
  function ResizableDivider({ index, className, ...props }, ref) {
    const { api, orientation, onChange } = useResizableLayoutContext()
    const startPosRef = React.useRef<number>(0)
    /** Length of the layout along the drag, negative where the panes run right to left. */
    const containerSizeRef = React.useRef<number>(0)

    const onPointerDown = React.useCallback(
      (e: React.PointerEvent<HTMLDivElement>) => {
        e.preventDefault()
        const target = e.currentTarget
        target.setPointerCapture(e.pointerId)

        // Get the container size to convert px delta to percentage
        const container = target.parentElement
        if (!container) return

        // The panes without the dividers between them, so that a line stays under the pointer.
        const lengths = getPaneLengths(container, orientation)
        const rect = container.getBoundingClientRect()
        const length =
          lengths.reduce((total, one) => total + one, 0) || (orientation === 'vertical' ? rect.height : rect.width)
        // Sizes count from the start, which is on the right in a right-to-left
        // page: there a move to the right makes the pane before it smaller.
        const rtl = orientation === 'horizontal' && getComputedStyle(target).direction === 'rtl'
        containerSizeRef.current = rtl ? -length : length
        api.measure(lengths)
        startPosRef.current =
          orientation === 'horizontal' ? e.clientX : e.clientY

        api.startResize(index)
      },
      [api, index, orientation],
    )

    const onPointerMove = React.useCallback(
      (e: React.PointerEvent<HTMLDivElement>) => {
        if (containerSizeRef.current === 0) return

        const currentPos =
          orientation === 'horizontal' ? e.clientX : e.clientY
        const pxDelta = currentPos - startPosRef.current
        const pctDelta = (pxDelta / containerSizeRef.current) * 100

        const before = [...api.collapsed]
        api.onResize(pctDelta)
        onChange(before)
      },
      [api, orientation, onChange],
    )

    // Also when the browser takes the pointer away; it lets go of the capture by itself.
    const endDrag = React.useCallback(() => {
      if (containerSizeRef.current === 0) return
      containerSizeRef.current = 0
      api.endResize()
    }, [api])

    const onKeyDown = React.useCallback(
      (e: React.KeyboardEvent<HTMLDivElement>) => {
        // Only the divider's own keys: something inside it may be typed in.
        if (e.target !== e.currentTarget) return
        const rtl = getComputedStyle(e.currentTarget).direction === 'rtl'
        const container = e.currentTarget.parentElement
        if (container) api.measure(getPaneLengths(container, orientation))
        const before = [...api.collapsed]
        if (!api.resizeWithKey(index, e, rtl)) return
        e.preventDefault()
        onChange(before)
      },
      [api, index, orientation, onChange],
    )

    return (
      <div
        ref={ref}
        {...api.getDividerAriaProps(index)}
        aria-label={api.dividerLabel}
        tabIndex={0}
        className={cn(resizableDividerVariants({ orientation }), className)}
        data-divider-index={index}
        onPointerDown={onPointerDown}
        onPointerMove={onPointerMove}
        onPointerUp={endDrag}
        onPointerCancel={endDrag}
        onKeyDown={onKeyDown}
        {...props}
      />
    )
  },
)
