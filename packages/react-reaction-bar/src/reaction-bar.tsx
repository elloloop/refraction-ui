import * as React from 'react'
import {
  createReactionBar,
  reactionBarStyles,
  reactionPillVariants,
  reactionAddButtonStyles,
  reactionAddIconStyles,
  reactionOverflowButtonStyles,
  reactionChipStyles,
  reactionTooltipStyles,
  reactionTooltipContentStyles,
  reactionEmojiStyles,
  reactionCountStyles,
  getReactorsTooltipAlign,
  type Reaction,
  type ReactionBarStrings,
  type ReactorsTooltipAlign,
} from '@refraction-ui/reaction-bar'
import { cn } from '@refraction-ui/shared'

const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/** Which edge of its pill an open tooltip should line up with to stay on screen. */
function measureTooltipAlign(tooltip: HTMLElement): ReactorsTooltipAlign {
  const chip = tooltip.parentElement ?? tooltip
  return getReactorsTooltipAlign({
    anchor: chip.getBoundingClientRect(),
    tooltipWidth: tooltip.getBoundingClientRect().width,
    viewportWidth: document.documentElement.clientWidth,
    direction: getComputedStyle(chip).direction === 'rtl' ? 'rtl' : 'ltr',
  })
}

/** A smiling face with a plus: a bare plus would read like one more "+N". */
const AddIcon = (
  <svg
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
    className={reactionAddIconStyles}
  >
    <path d="M22 11v1a10 10 0 1 1-9-10M8 14s1.5 2 4 2 4-2 4-2M9 9h.01M15 9h.01M16 5h6M19 2v6" />
  </svg>
)

export interface ReactionBarProps {
  reactions: Reaction[]
  /**
   * Called with a reaction's emoji when its pill is activated. Without it the
   * reactions are shown and cannot be pressed.
   */
  onToggle?: (emoji: string) => void
  /**
   * Called when the add-reaction button is activated, with the button itself
   * so the caller can anchor its emoji picker to it. The button renders only
   * when this is given.
   */
  onAddReaction?: (trigger: HTMLButtonElement) => void
  /** Set false to hide the add-reaction button. Default: true. */
  showAddButton?: boolean
  /**
   * Reactions shown before a "+N" button that expands the bar (and then
   * collapses it again). Omit to show every reaction.
   */
  maxVisible?: number
  /** Set false to leave the counts out. A count of 0 is never shown. Default: true. */
  showCounts?: boolean
  /**
   * Draws a reaction, for artwork of your own in place of the emoji. The
   * reaction keeps its name, so what is drawn needs none.
   */
  renderGlyph?: (reaction: Reaction) => React.ReactNode
  /** Overrides for the user-facing strings (English defaults). */
  strings?: Partial<ReactionBarStrings>
  className?: string
}

export const ReactionBar = React.forwardRef<HTMLDivElement, ReactionBarProps>(
  function ReactionBar(
    {
      reactions,
      onToggle,
      onAddReaction,
      showAddButton = true,
      maxVisible,
      showCounts = true,
      renderGlyph,
      strings,
      className,
    },
    ref,
  ) {
    const [expanded, setExpanded] = React.useState(false)
    // The emoji whose who-reacted tooltip is showing.
    const [tooltipFor, setTooltipFor] = React.useState<string | null>(null)
    const [tooltipAlign, setTooltipAlign] = React.useState<ReactorsTooltipAlign>('start')
    // Focus that follows a pointer press is not keyboard focus: it should not
    // open a tooltip on touch, where there is no hover to close it again.
    const pointerPressed = React.useRef(false)
    // React ids agree across SSR and hydration, unlike the core's counter.
    const idPrefix = `rfr-reactions-${React.useId()}`

    const interactive = onToggle !== undefined
    const api = createReactionBar({ reactions, onToggle, maxVisible, expanded, interactive, strings, idPrefix })

    const openTooltip = reactions.find((reaction) => reaction.emoji === tooltipFor)
    const openTooltipId = openTooltip ? api.getReactorsTooltip(openTooltip)?.id : undefined

    // Measured before paint, so a flipped tooltip never shows in the wrong place.
    useIsomorphicLayoutEffect(() => {
      const tooltip = openTooltipId ? document.getElementById(openTooltipId) : null
      if (tooltip) setTooltipAlign(measureTooltipAlign(tooltip))
    }, [openTooltipId])

    React.useEffect(() => {
      if (tooltipFor === null) return
      function dismiss(event: KeyboardEvent) {
        if (event.key === 'Escape') setTooltipFor(null)
      }
      document.addEventListener('keydown', dismiss)
      return () => document.removeEventListener('keydown', dismiss)
    }, [tooltipFor])

    function closeTooltip(emoji: string) {
      setTooltipFor((current) => (current === emoji ? null : current))
    }

    function renderReaction(reaction: Reaction) {
      const tooltip = api.getReactorsTooltip(reaction)
      const pill = React.createElement(
        interactive ? 'button' : 'span',
        {
          key: tooltip ? undefined : reaction.emoji,
          className: reactionPillVariants({
            state: reaction.userReacted ? 'active' : 'inactive',
            interactive: interactive ? 'true' : 'false',
          }),
          ...(interactive && { type: 'button', onClick: () => api.toggle(reaction.emoji) }),
          ...api.getReactionAriaProps(reaction),
          // Who reacted is for the keyboard too, also where nothing is pressed.
          ...(tooltip && !interactive && { tabIndex: 0 }),
          ...(tooltip && {
            onPointerDown: () => {
              pointerPressed.current = true
            },
            onFocus: () => {
              if (!pointerPressed.current) setTooltipFor(reaction.emoji)
              pointerPressed.current = false
            },
            onBlur: () => {
              pointerPressed.current = false
              closeTooltip(reaction.emoji)
            },
            onKeyDown: (event: React.KeyboardEvent<HTMLElement>) => {
              // Escape belongs to the open tooltip first, not to an enclosing
              // dialog or popover.
              if (event.key === 'Escape' && tooltipFor === reaction.emoji) {
                event.stopPropagation()
                setTooltipFor(null)
              }
            },
          }),
        },
        React.createElement('span', { className: reactionEmojiStyles }, renderGlyph ? renderGlyph(reaction) : reaction.emoji),
        showCounts &&
          reaction.count > 0 &&
          React.createElement('span', { className: reactionCountStyles }, reaction.count),
      )
      if (!tooltip) return pill

      return React.createElement(
        'span',
        {
          key: reaction.emoji,
          className: reactionChipStyles,
          onPointerEnter: (event: React.PointerEvent<HTMLSpanElement>) => {
            if (event.pointerType !== 'touch') setTooltipFor(reaction.emoji)
          },
          onPointerLeave: () => closeTooltip(reaction.emoji),
        },
        pill,
        React.createElement(
          'span',
          {
            id: tooltip.id,
            role: tooltip.role,
            className: reactionTooltipStyles,
            hidden: tooltipFor !== reaction.emoji,
            'data-align': tooltipFor === reaction.emoji ? tooltipAlign : undefined,
          },
          React.createElement('span', { className: reactionTooltipContentStyles }, tooltip.text),
        ),
      )
    }

    return React.createElement(
      'div',
      { ref, ...api.ariaProps, className: cn(reactionBarStyles, className) },
      api.visibleReactions.map(renderReaction),
      api.overflowButtonAriaProps &&
        React.createElement(
          'button',
          {
            type: 'button',
            className: reactionOverflowButtonStyles,
            onClick: () => setExpanded((open) => !open),
            ...api.overflowButtonAriaProps,
          },
          api.overflowButtonText,
        ),
      showAddButton &&
        onAddReaction &&
        React.createElement(
          'button',
          {
            type: 'button',
            className: reactionAddButtonStyles,
            onClick: (event: React.MouseEvent<HTMLButtonElement>) =>
              onAddReaction(event.currentTarget),
            ...api.addButtonAriaProps,
          },
          AddIcon,
        ),
    )
  },
)
