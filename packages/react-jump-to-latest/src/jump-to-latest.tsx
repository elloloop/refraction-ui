import * as React from 'react'
import type { VirtualListHandle } from '@refraction-ui/react-virtual-list'
import {
  createJumpToLatestAnnouncer,
  createJumpToLatestFollowState,
  createJumpToLatestState,
  getJumpToLatestButtonProps,
  getJumpToLatestFirstUnreadIndex,
  getJumpToLatestFirstUnreadKey,
  getJumpToLatestLabel,
  getJumpToLatestLiveRegionProps,
  isJumpToLatestAtEnd,
  isJumpToLatestVisible,
  jumpToLatestIconClass,
  jumpToLatestLabelClass,
  jumpToLatestLiveRegionClass,
  jumpToLatestReducer,
  jumpToLatestVariants,
  resolveJumpToLatestScrollBehavior,
  updateJumpToLatestFollow,
  JUMP_TO_LATEST_DEFAULT_ANNOUNCE_DELAY,
  JUMP_TO_LATEST_DEFAULT_THRESHOLD,
  type JumpToLatestAction,
  type JumpToLatestCountFormatter,
  type JumpToLatestKey,
  type JumpToLatestScrollBehavior,
  type JumpToLatestTarget,
} from '@refraction-ui/jump-to-latest'
import { cn } from '@refraction-ui/shared'

export type {
  JumpToLatestCountFormatter,
  JumpToLatestKey,
  JumpToLatestScrollBehavior,
  JumpToLatestTarget,
}

const REDUCED_MOTION_QUERY = '(prefers-reduced-motion: reduce)'

const useIsomorphicLayoutEffect =
  typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

function prefersReducedMotion(): boolean {
  if (typeof window === 'undefined' || typeof window.matchMedia !== 'function') return false
  return window.matchMedia(REDUCED_MOTION_QUERY).matches
}

function isElement(node: Node): node is Element {
  return node.nodeType === 1
}

/** Calls `onChange` whenever a scroller, or something that lies in it, changes its size. */
function observeContentSize(scroller: HTMLElement, onChange: () => void): () => void {
  if (typeof ResizeObserver === 'undefined') return () => {}
  const sizes = new ResizeObserver(onChange)
  sizes.observe(scroller)
  for (const child of Array.from(scroller.children)) sizes.observe(child)
  const children = new MutationObserver((records) => {
    for (const { removedNodes, addedNodes } of records) {
      for (const node of Array.from(removedNodes)) if (isElement(node)) sizes.unobserve(node)
      for (const node of Array.from(addedNodes)) if (isElement(node)) sizes.observe(node)
    }
    onChange()
  })
  children.observe(scroller, { childList: true })
  return () => {
    sizes.disconnect()
    children.disconnect()
  }
}

/** Options for {@link JumpToLatestController.jump} / `jumpToFirstUnread`. */
export interface JumpToLatestJumpOptions {
  /** Defaults to `'smooth'`; always `'auto'` (instant) under `prefers-reduced-motion`. */
  behavior?: JumpToLatestScrollBehavior
}

/** The first item the reader missed, handed to {@link UseJumpToLatestOptions.scrollToItem}. */
export interface JumpToLatestItemTarget {
  /** `null` when tracking by `count` rather than `keys`. */
  key: JumpToLatestKey | null
  index: number
}

export interface UseJumpToLatestOptions {
  /**
   * A plain scroll container. Use this or `listRef`. It may mount after the
   * hook or be replaced; the listener follows it on the next render.
   */
  scrollRef?: React.RefObject<HTMLElement | null>
  /** A VirtualList handle. Use this or `scrollRef`. */
  listRef?: React.RefObject<VirtualListHandle | null>
  /**
   * Item keys in list order (the VirtualList's `getItemKey` values). Lets the
   * tracker tell new items from loaded history and survive deletions.
   */
  keys?: readonly JumpToLatestKey[]
  /** Item count, when keys are not available. Every increase while away counts as new. */
  count?: number
  /** Distance in px from the end that still counts as at the end. */
  threshold?: number
  /**
   * Plain scrollers only: keep a reader who is at the end there, when items
   * arrive and when what is there grows, such as an answer that is still being
   * written. A reader who scrolls up is left alone. (A VirtualList with
   * `anchor="end"` already does all this.)
   */
  stickToEnd?: boolean
  /**
   * Plain scrollers only: scroll the first unread item into view. Without it
   * `jumpToFirstUnread` falls back to the end. A VirtualList needs nothing:
   * its handle's `scrollToKey` / `scrollToIndex` is used.
   */
  scrollToItem?: (target: JumpToLatestItemTarget, behavior: JumpToLatestScrollBehavior) => void
}

/** State and actions for a {@link JumpToLatest} pill. */
export interface JumpToLatestController {
  /** Whether the reader is at (within `threshold` of) the end. */
  atEnd: boolean
  /** Items that arrived since the reader left the end. */
  newCount: number
  /** Key of the first missed item (keyed tracking only), or `null`. */
  firstUnreadKey: JumpToLatestKey | null
  /** Index of the first missed item, or `null`. */
  firstUnreadIndex: number | null
  /** Scroll to the end. */
  jump(options?: JumpToLatestJumpOptions): void
  /** Scroll to the first missed item and mark everything read; the end when nothing is unread. */
  jumpToFirstUnread(options?: JumpToLatestJumpOptions): void
  /** The tracked scroll container. */
  getScrollElement(): HTMLElement | null
}

/**
 * Tracks whether a scroll container (or a VirtualList) is at its end and how
 * many items arrived while the reader was away. All counting rules live in
 * the pure `jumpToLatestReducer`; this hook only feeds it DOM measurements.
 */
export function useJumpToLatest(options: UseJumpToLatestOptions = {}): JumpToLatestController {
  const { keys, count, threshold = JUMP_TO_LATEST_DEFAULT_THRESHOLD } = options
  const itemCount = keys ? keys.length : (count ?? 0)
  const [state, dispatch] = React.useReducer(
    jumpToLatestReducer,
    { keys, count: itemCount },
    createJumpToLatestState,
  )

  // Read inside listeners and imperative calls without re-subscribing.
  const optionsRef = React.useRef(options)
  optionsRef.current = options
  const stateRef = React.useRef(state)
  stateRef.current = state
  const thresholdRef = React.useRef(threshold)
  thresholdRef.current = threshold

  const getScrollElement = React.useCallback((): HTMLElement | null => {
    const { scrollRef, listRef } = optionsRef.current
    return scrollRef?.current ?? listRef?.current?.getScrollElement() ?? null
  }, [])

  // Not state: a size change has to know at once whether the reader has moved.
  const followRef = React.useRef(createJumpToLatestFollowState())

  /** Notes where the reader is. False while the scroller is not laid out. */
  const track = React.useCallback((el: HTMLElement): boolean => {
    followRef.current = updateJumpToLatestFollow(followRef.current, el, thresholdRef.current)
    return followRef.current.metrics !== null
  }, [])

  const measure = React.useCallback(() => {
    const el = getScrollElement()
    if (!el || !track(el)) return
    dispatch({ type: 'atEnd', atEnd: isJumpToLatestAtEnd(el, thresholdRef.current) })
  }, [getScrollElement, track])

  const stickToEndIfFollowing = React.useCallback((el: HTMLElement) => {
    const { stickToEnd, listRef } = optionsRef.current
    if (stickToEnd && !listRef && followRef.current.following) el.scrollTop = el.scrollHeight
  }, [])

  // The end moved without a scroll event: take a reader who follows it along.
  const handleSizeChange = React.useCallback(() => {
    const el = getScrollElement()
    if (!el) return
    track(el)
    stickToEndIfFollowing(el)
    measure()
  }, [getScrollElement, track, stickToEndIfFollowing, measure])

  React.useEffect(() => {
    window.addEventListener('resize', handleSizeChange)
    return () => window.removeEventListener('resize', handleSizeChange)
  }, [handleSizeChange])

  // A new threshold can change the answer without any scrolling.
  const isFirstThresholdRun = React.useRef(true)
  React.useEffect(() => {
    if (isFirstThresholdRun.current) {
      isFirstThresholdRun.current = false
      return
    }
    measure()
  }, [threshold, measure])

  // Items changed: count them against where the reader was *before* the
  // change (arrivals seen at the end are not new), then re-measure, since
  // the content height moved without a scroll event.
  const isFirstItemsRun = React.useRef(true)
  useIsomorphicLayoutEffect(() => {
    if (isFirstItemsRun.current) {
      isFirstItemsRun.current = false
      return
    }
    const action: JumpToLatestAction = keys
      ? { type: 'items', keys }
      : { type: 'items', count: itemCount }
    // `keys` is usually a fresh array every render; the pure reducer says
    // whether anything really changed, so equal lists cost no dispatch or scroll.
    const previous = stateRef.current
    if (jumpToLatestReducer(previous, action) === previous) return
    dispatch(action)
    const el = getScrollElement()
    if (previous.atEnd) followRef.current = { ...followRef.current, following: true }
    if (el) stickToEndIfFollowing(el)
    measure()
  }, [keys, itemCount, getScrollElement, stickToEndIfFollowing, measure])

  // The scroller can mount after the hook (`loading ? <Spinner /> : <div ref={scrollRef}>`),
  // be swapped for another, or come from a VirtualList whose element changes.
  // Refs don't trigger renders, so check after every render (no deps) and
  // move the listeners when the element differs. Declared after the items
  // effect so arrivals in the same render are counted before re-measuring.
  const subscriptionRef = React.useRef<{ el: HTMLElement; stop: () => void } | null>(null)
  useIsomorphicLayoutEffect(() => {
    const el = getScrollElement()
    if (el === (subscriptionRef.current?.el ?? null)) return
    subscriptionRef.current?.stop()
    subscriptionRef.current = null
    if (!el) return
    el.addEventListener('scroll', measure, { passive: true })
    // A VirtualList watches the sizes of its items itself.
    const stopObserving = optionsRef.current.listRef ? null : observeContentSize(el, handleSizeChange)
    subscriptionRef.current = {
      el,
      stop: () => {
        el.removeEventListener('scroll', measure)
        stopObserving?.()
      },
    }
    followRef.current = createJumpToLatestFollowState()
    measure()
  })
  React.useEffect(
    () => () => {
      subscriptionRef.current?.stop()
      subscriptionRef.current = null
    },
    [],
  )

  const jump = React.useCallback(
    (jumpOptions?: JumpToLatestJumpOptions) => {
      const behavior = resolveJumpToLatestScrollBehavior(prefersReducedMotion(), jumpOptions?.behavior)
      const handle = optionsRef.current.listRef?.current
      if (handle) {
        handle.scrollToEnd({ behavior })
      } else {
        const el = getScrollElement()
        if (!el) return
        // A smooth jump takes a while; what grows meanwhile must not leave it short.
        followRef.current = { ...followRef.current, following: true }
        if (typeof el.scrollTo === 'function') el.scrollTo({ top: el.scrollHeight, behavior })
        else el.scrollTop = el.scrollHeight
      }
      // An instant jump lands before any scroll event; a smooth one reports in as it moves.
      measure()
    },
    [getScrollElement, measure],
  )

  const jumpToFirstUnread = React.useCallback(
    (jumpOptions?: JumpToLatestJumpOptions) => {
      const current = stateRef.current
      const index = getJumpToLatestFirstUnreadIndex(current)
      const key = getJumpToLatestFirstUnreadKey(current)
      const handle = optionsRef.current.listRef?.current
      const scrollToItem = optionsRef.current.scrollToItem
      if (index === null || (!handle && !scrollToItem)) {
        jump(jumpOptions)
        return
      }
      const behavior = resolveJumpToLatestScrollBehavior(prefersReducedMotion(), jumpOptions?.behavior)
      if (handle) {
        if (key !== null) handle.scrollToKey(key, { align: 'start', behavior })
        else handle.scrollToIndex(index, { align: 'start', behavior })
      } else {
        scrollToItem?.({ key, index }, behavior)
      }
      // The reader is now at what they missed; the next press goes to the end.
      dispatch({ type: 'markRead' })
      measure()
    },
    [jump, measure],
  )

  const firstUnreadKey = getJumpToLatestFirstUnreadKey(state)
  const firstUnreadIndex = React.useMemo(() => getJumpToLatestFirstUnreadIndex(state), [state])

  return React.useMemo(
    () => ({
      atEnd: state.atEnd,
      newCount: state.newCount,
      firstUnreadKey,
      firstUnreadIndex,
      jump,
      jumpToFirstUnread,
      getScrollElement,
    }),
    [state.atEnd, state.newCount, firstUnreadKey, firstUnreadIndex, jump, jumpToFirstUnread, getScrollElement],
  )
}

export interface JumpToLatestProps
  extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, 'children' | 'type'> {
  /** The tracker from {@link useJumpToLatest} (or any object of the same shape). */
  controller: JumpToLatestController
  /** `'latest'` scrolls to the end; `'first-unread'` to the first missed item. */
  jumpTo?: JumpToLatestTarget
  /** Pluralised count text. Defaults to `1 new message` / `3 new messages`. */
  formatNewCount?: JumpToLatestCountFormatter
  /** Text when away with nothing new. Defaults to `Jump to latest`. */
  latestLabel?: string
  /** Live-region text for arrivals. Defaults to `formatNewCount`. */
  formatAnnouncement?: JumpToLatestCountFormatter
  /** Window in ms over which arrivals are coalesced into one announcement. */
  announceDelay?: number
}

/** Global timers, wrapped so the core's announcer can stay clock-free. */
const browserTimers = {
  setTimeout: (callback: () => void, ms: number): unknown => globalThis.setTimeout(callback, ms),
  clearTimeout: (handle: unknown) => globalThis.clearTimeout(handle as ReturnType<typeof setTimeout>),
}

function useJumpToLatestAnnouncement(
  atEnd: boolean,
  newCount: number,
  format: JumpToLatestCountFormatter,
  delay: number,
): string {
  const [message, setMessage] = React.useState('')
  const formatRef = React.useRef(format)
  formatRef.current = format

  const announcerRef = React.useRef<ReturnType<typeof createJumpToLatestAnnouncer> | null>(null)
  React.useEffect(() => {
    const announcer = createJumpToLatestAnnouncer({
      timers: browserTimers,
      delay,
      onAnnounce: (count) => setMessage(formatRef.current(count)),
      onClear: () => setMessage(''),
    })
    announcerRef.current = announcer
    return () => {
      announcer.dispose()
      announcerRef.current = null
    }
  }, [delay])

  // Declared after the announcer effect so the first update (the baseline)
  // reaches it on mount.
  React.useEffect(() => {
    announcerRef.current?.update({ atEnd, newCount })
  }, [atEnd, newCount, delay])

  return message
}

function ArrowDownIcon() {
  return (
    <svg
      className={jumpToLatestIconClass}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      focusable="false"
    >
      <path d="M12 5v14" />
      <path d="m19 12-7 7-7-7" />
    </svg>
  )
}

/**
 * JumpToLatest — a pill that returns a scrolled-back reader to the newest
 * item. It shows while the reader is away from the end ("3 new messages", or
 * "Jump to latest" when nothing is new), scrolls on click/Enter/Space
 * (smooth, instant under reduced motion), and politely announces arrivals.
 * Position it yourself (e.g. absolutely over the bottom of the list).
 */
export const JumpToLatest = React.forwardRef<HTMLButtonElement, JumpToLatestProps>(
  function JumpToLatest(
    {
      controller,
      jumpTo = 'latest',
      formatNewCount,
      latestLabel,
      formatAnnouncement,
      announceDelay = JUMP_TO_LATEST_DEFAULT_ANNOUNCE_DELAY,
      className,
      onClick,
      ...props
    },
    ref,
  ) {
    const { atEnd, newCount } = controller
    const visible = isJumpToLatestVisible(atEnd)
    const label = getJumpToLatestLabel(newCount, { formatNewCount, latestLabel })
    const announcement = useJumpToLatestAnnouncement(
      atEnd,
      newCount,
      formatAnnouncement ?? ((count) => getJumpToLatestLabel(count, { formatNewCount, latestLabel })),
      announceDelay,
    )

    const buttonRef = React.useRef<HTMLButtonElement | null>(null)
    const setRefs = React.useCallback(
      (node: HTMLButtonElement | null) => {
        buttonRef.current = node
        if (typeof ref === 'function') ref(node)
        else if (ref) ref.current = node
      },
      [ref],
    )

    // A pill pressed from the keyboard hides once the jump lands; don't leave
    // focus on a hidden control — hand it to the (focusable) scroller.
    React.useEffect(() => {
      const button = buttonRef.current
      if (visible || !button || button.ownerDocument.activeElement !== button) return
      const scroller = controller.getScrollElement()
      if (scroller && scroller.tabIndex >= 0) scroller.focus({ preventScroll: true })
    }, [visible, controller])

    const handleClick = (event: React.MouseEvent<HTMLButtonElement>) => {
      onClick?.(event)
      if (event.defaultPrevented || !visible) return
      if (jumpTo === 'first-unread') controller.jumpToFirstUnread()
      else controller.jump()
    }

    return (
      <>
        <button
          ref={setRefs}
          type="button"
          className={cn(jumpToLatestVariants({ visible: visible ? 'true' : 'false' }), className)}
          data-jump-to={jumpTo}
          {...props}
          {...getJumpToLatestButtonProps(visible)}
          onClick={handleClick}
        >
          <ArrowDownIcon />
          <span className={jumpToLatestLabelClass}>{label}</span>
        </button>
        <span className={jumpToLatestLiveRegionClass} {...getJumpToLatestLiveRegionProps()}>
          {announcement}
        </span>
      </>
    )
  },
)
