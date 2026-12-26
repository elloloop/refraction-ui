import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property animated text reads. */
export const animatedTextTokens: TokenContract = {
  name: 'animated-text',
  tokens: {
    fg: { variable: '--rfr-animated-text-fg', fallback: 'inherit', description: 'The word that changes' },
    'cursor-fg': { variable: '--rfr-animated-text-cursor-fg', fallback: 'currentColor', description: 'Cursor of the typewriter' },
    'cursor-width': { variable: '--rfr-animated-text-cursor-width', fallback: 'max(1px,0.08em)', description: 'Its width' },
    'cursor-gap': { variable: '--rfr-animated-text-cursor-gap', fallback: '0.06em', description: 'Room between the last letter and the cursor' },
    'cursor-duration': { variable: '--rfr-animated-text-cursor-duration', fallback: '1s', description: 'Time of one blink' },
  },
}

/** One word of several. The adapters give the fade its duration. */
export const animatedTextVariants = cva({
  base: 'inline-block text-[color:var(--rfr-animated-text-fg,inherit)] transition-opacity motion-reduce:transition-none',
  variants: {
    state: {
      entering: 'opacity-100',
      exiting: 'opacity-0',
      idle: 'opacity-100',
    },
  },
  defaultVariants: {
    state: 'idle',
  },
})

/**
 * The letters typed so far, with the cursor after them. The cursor takes no
 * room and is no place to break a line, so no letter moves because of it.
 */
export const typewriterVariants = cva({
  base: 'inline',
  variants: {
    cursor: {
      blinking:
        "after:content-[''] after:ms-[var(--rfr-animated-text-cursor-gap,0.06em)] after:me-[calc(-1*(var(--rfr-animated-text-cursor-gap,0.06em)+var(--rfr-animated-text-cursor-width,max(1px,0.08em))))] after:border-solid after:border-0 after:border-s-[length:var(--rfr-animated-text-cursor-width,max(1px,0.08em))] after:border-[color:var(--rfr-animated-text-cursor-fg,currentColor)] after:animate-[rfr-typewriter-blink_var(--rfr-animated-text-cursor-duration,1s)_step-end_infinite] motion-reduce:after:animate-none",
      hidden: '',
    },
  },
  defaultVariants: {
    cursor: 'blinking',
  },
})

/**
 * The letters still to come. They hold their place from the start, so a word
 * never jumps to the next line half typed and the page does not grow.
 */
export const typewriterRestClass = 'invisible'

/**
 * The blink, shipped with the library so that an app needs no global CSS for
 * it; the adapters render it with the typewriter.
 */
export const typewriterStyles = '@keyframes rfr-typewriter-blink{50%{opacity:0}}'
