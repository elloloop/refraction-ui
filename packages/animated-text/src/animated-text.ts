export interface AnimatedTextProps {
  /** The words, shown one after the other. */
  words: string[]
  /** Milliseconds from one word to the next. Default: 2500 */
  interval?: number
  /** Milliseconds a change takes, half for the old word to leave and half for the new one to come. Default: 1000 */
  transitionDuration?: number
}

/** How a text comes in: it fades in, or slides up while it does. */
export type AnimatedTextType = 'fade' | 'slide-up'

export interface EnteringTextProps {
  /** A text that comes in once. Another one starts over. */
  text: string
  /** How it comes in. Default: `fade` */
  type?: AnimatedTextType
  /** Milliseconds it takes to come in. Default: 500 */
  duration?: number
  /** Called when all of it is there; at once for someone who asked for less motion. */
  onFinished?: () => void
}

export interface AnimatedTextState {
  currentIndex: number
}

export interface AnimatedTextAPI {
  /** Get the current word */
  getCurrentWord: () => string
  /** Get the next index (wraps around) */
  getNextIndex: () => number
  /** Current state */
  state: AnimatedTextState
}

export interface TypewriterProps {
  /** The text to type out. Another one starts over. */
  text: string
  /** Milliseconds from one letter to the next. Default: 50 */
  speed?: number
  /** Milliseconds before the first letter. Default: 0 */
  startDelay?: number
  /** Called when the last letter is there; at once for someone who asked for less motion. */
  onFinished?: () => void
}

export interface TypewriterState {
  currentIndex: number
}

export interface TypewriterAPI {
  /** Get the currently visible portion of text */
  getVisibleText: () => string
  /** Whether the typewriter has finished */
  isComplete: () => boolean
  /** Current state */
  state: TypewriterState
}

export function createAnimatedText(props: AnimatedTextProps): AnimatedTextAPI {
  const { words } = props

  const state: AnimatedTextState = {
    currentIndex: 0,
  }

  function getCurrentWord(): string {
    if (words.length === 0) return ''
    return words[state.currentIndex]
  }

  function getNextIndex(): number {
    if (words.length === 0) return 0
    return (state.currentIndex + 1) % words.length
  }

  return {
    getCurrentWord,
    getNextIndex,
    state,
  }
}

export function createTypewriter(props: TypewriterProps): TypewriterAPI {
  const { text } = props

  const state: TypewriterState = {
    currentIndex: 0,
  }

  function getVisibleText(): string {
    return text.slice(0, state.currentIndex)
  }

  function isComplete(): boolean {
    return state.currentIndex >= text.length
  }

  return {
    getVisibleText,
    isComplete,
    state,
  }
}
