import * as React from 'react'
import {
  createResizableLayout,
  resizableLayoutVariants,
  resizableDividerVariants,
  resizablePaneVariants,
  type ResizableLayoutProps as CoreProps,
  type ResizableLayoutAPI,
} from '@refraction-ui/resizable-layout'
import { cn, devWarn } from '@refraction-ui/shared'
import type { Orientation } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

interface ResizableLayoutContextValue {
  api: ResizableLayoutAPI
  orientation: Orientation
  sizes: number[]
  setSizes: (sizes: number[]) => void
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
  defaultSizes?: number[]
  minSizes?: number[]
  maxSizes?: number[]
  persistKey?: string
  onSizesChange?: (sizes: number[]) => void
}

/**
 * ResizableLayout — flex container with resizable panes separated by draggable dividers.
 * Uses pointer events for cross-platform drag support.
 */
export const ResizableLayout = React.forwardRef<HTMLDivElement, ResizableLayoutProps>(
  function ResizableLayout(
    {
      orientation = 'horizontal',
      defaultSizes = [50, 50],
      minSizes,
      maxSizes,
      persistKey,
      onSizesChange,
      className,
      style,
      children,
      ...props
    },
    ref,
  ) {
    const options = { orientation, defaultSizes, minSizes, maxSizes }
    const [api, setApi] = React.useState<ResizableLayoutAPI>(() => createResizableLayout(options))
    const [sizes, setSizesState] = React.useState<number[]>(api.sizes)

    // The server does not know what this browser remembers, so the first render
    // is the same in both and the remembered sizes come right after it.
    useIsomorphicLayoutEffect(() => {
      if (!persistKey) return
      const remembering = createResizableLayout({ ...options, persistKey })
      setApi(remembering)
      setSizesState([...remembering.sizes])
      // The other options count only when a layout is made, as they do without a key.
    }, [persistKey])

    const setSizes = React.useCallback(
      (newSizes: number[]) => {
        setSizesState([...newSizes])
        onSizesChange?.(newSizes)
      },
      [onSizesChange],
    )

    const cssVars = React.useMemo(() => {
      const vars: Record<string, string> = {}
      for (let i = 0; i < sizes.length; i++) {
        vars[`--rfr-pane-${i}-size`] = `${sizes[i]}%`
      }
      return vars
    }, [sizes])

    const contextValue = React.useMemo<ResizableLayoutContextValue>(
      () => ({ api, orientation, sizes, setSizes }),
      [api, orientation, sizes, setSizes],
    )

    return (
      <ResizableLayoutContext.Provider value={contextValue}>
        <div
          ref={ref}
          className={cn(resizableLayoutVariants({ orientation }), className)}
          style={{ ...cssVars, ...style }}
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
 * ResizablePane — a single pane whose size is driven by CSS custom properties.
 */
export const ResizablePane = React.forwardRef<HTMLDivElement, ResizablePaneProps>(
  function ResizablePane({ index, className, style, children, ...props }, ref) {
    const { orientation, sizes } = useResizableLayoutContext()
    const size = sizes[index] ?? 50

    const paneStyle: React.CSSProperties = {
      flexBasis: `${size}%`,
      flexGrow: 0,
      // The panes make up 100%, and give the dividers their room.
      flexShrink: 1,
      ...style,
    }

    return (
      <div
        ref={ref}
        className={cn(resizablePaneVariants({ orientation }), className)}
        style={paneStyle}
        data-pane-index={index}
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
 * With the keyboard, the arrow keys step it and Home and End take it to its limits.
 */
export const ResizableDivider = React.forwardRef<HTMLDivElement, ResizableDividerProps>(
  function ResizableDivider({ index, className, ...props }, ref) {
    const { api, orientation, setSizes } = useResizableLayoutContext()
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

        const rect = container.getBoundingClientRect()
        // Sizes count from the start, which is on the right in a right-to-left
        // page: there a move to the right makes the pane before it smaller.
        const rtl = getComputedStyle(target).direction === 'rtl'
        containerSizeRef.current =
          orientation === 'vertical' ? rect.height : rtl ? -rect.width : rect.width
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

        api.onResize(pctDelta)
        setSizes([...api.sizes])
      },
      [api, orientation, setSizes],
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
        if (!api.resizeWithKey(index, e, rtl)) return
        e.preventDefault()
        setSizes([...api.sizes])
      },
      [api, index, setSizes],
    )

    return (
      <div
        ref={ref}
        {...api.getDividerAriaProps(index)}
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
