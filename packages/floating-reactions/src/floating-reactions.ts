/**
 * Headless core for floating emoji reactions.
 *
 * An emoji burst overlay where reactions animate upward and fade — distinct
 * from the static reaction-bar (which shows counts). This module is JSX-free
 * and framework-agnostic; adapters consume it and manage timing with
 * REACTION_LIFETIME_MS.
 */

/** A single transient reaction displayed in the overlay. */
export interface FloatingReaction {
  /** Stable unique id assigned by the adapter (used as React key / tracker). */
  id: string
  /** The emoji character(s) to display, e.g. '👋' or '❤️'. */
  emoji: string
  /**
   * Horizontal offset bucket (0-indexed). Adapters use laneOffsetPercent() to
   * convert this into a CSS left % so multiple reactions spread across the
   * overlay rather than stacking.
   */
  lane?: number
}

/**
 * How long (ms) a floating reaction should live before the adapter removes it.
 * Adapters drive their setTimeout-based auto-expiry with it, and the
 * library's stylesheet (`floatingReactionsStyles`) takes its animation
 * duration from it, so a reaction is removed as its animation ends.
 */
export const REACTION_LIFETIME_MS = 3000

/**
 * Data attribute on each item of the overlay. The library's stylesheet
 * animates exactly the elements that carry it; an item without it, such as a
 * `ReactionBurst` preview, holds still.
 */
export const FLOATING_REACTION_ITEM_ATTRIBUTE = 'data-floating-reaction'

/**
 * Compute the horizontal left-offset percentage for a given lane bucket.
 *
 * Pure and deterministic — safe to call in tests and SSR.
 *
 * @param lane  Zero-indexed lane number (clamped to [0, lanes-1]).
 * @param lanes Total number of lanes (default 5).
 * @returns A percentage value in [0, 100].
 *
 * @example
 * laneOffsetPercent(0, 5) // 10
 * laneOffsetPercent(2, 5) // 50
 * laneOffsetPercent(4, 5) // 90
 */
export function laneOffsetPercent(lane = 0, lanes = 5): number {
  if (lanes <= 0) return 50
  const clamped = Math.max(0, Math.min(lane, lanes - 1))
  // Divide [0,100] into `lanes` equal buckets and return the centre of each.
  const step = 100 / lanes
  return step * clamped + step / 2
}

/** Adds a reaction to those on their way up, once: one with an `id` that is there already changes nothing. */
export function addFloatingReaction(reactions: FloatingReaction[], added: FloatingReaction): FloatingReaction[] {
  return reactions.some(({ id }) => id === added.id) ? reactions : [...reactions, added]
}

/**
 * The CSS `left` of a reaction in a lane: the middle of that lane, and never so
 * near to an edge that a narrow overlay cuts the emoji.
 */
export function laneLeft(lane = 0, lanes = 5): string {
  const half = 'calc(var(--rfr-floating-reactions-size,2rem)/2)'
  return `clamp(${half},${laneOffsetPercent(lane, lanes)}%,calc(100% - ${half}))`
}

export interface FloatingReactionsAriaProps {
  role: string
  'aria-live': 'polite' | 'assertive' | 'off'
  /** `false`: only the reaction that arrives is read, not all that are still there. */
  'aria-atomic': 'true' | 'false'
  'aria-label': string
}

export interface FloatingReactionsAPI {
  /** ARIA attributes to spread on the overlay container. */
  ariaProps: FloatingReactionsAriaProps
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
  /** Data attributes to spread on each reaction item, so it floats away. */
  itemDataAttributes: Record<string, string>
}

/**
 * Build the framework-agnostic accessibility and data props for the overlay
 * container.
 *
 * The overlay is a `role="status"` live region so screen readers announce
 * incoming reactions without interrupting the user (polite).
 */
export function createFloatingReactions(): FloatingReactionsAPI {
  const ariaProps: FloatingReactionsAriaProps = {
    role: 'status',
    'aria-live': 'polite',
    'aria-atomic': 'false',
    'aria-label': 'Reactions',
  }

  const dataAttributes: Record<string, string> = {
    'data-component': 'floating-reactions',
  }

  const itemDataAttributes: Record<string, string> = {
    [FLOATING_REACTION_ITEM_ATTRIBUTE]: '',
  }

  return { ariaProps, dataAttributes, itemDataAttributes }
}
