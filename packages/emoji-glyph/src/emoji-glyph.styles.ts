import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a glyph reads. Its size is a prop. */
export const emojiGlyphTokens: TokenContract = {
  name: 'emoji-glyph',
  tokens: {
    offset: { variable: '--rfr-emoji-glyph-offset', fallback: '-0.125em', description: 'Where its foot is on a line of text, measured up from the baseline' },
    'native-size': { variable: '--rfr-emoji-glyph-native-size', fallback: '0.9em', description: 'Font size of the native glyph, as a share of the box. An emoji font draws wider than its font size, so 1em would touch the next word' },
    duration: { variable: '--rfr-emoji-glyph-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the art takes to appear over the native glyph' },
  },
}

/**
 * The glyph box. Sized by the adapter (width, height and font-size all follow
 * `size`), it sits on the text baseline like an inline icon.
 */
export const emojiGlyphClass = [
  'relative inline-flex shrink-0 items-center justify-center whitespace-nowrap',
  'align-[var(--rfr-emoji-glyph-offset,-0.125em)] leading-none select-none',
  // Without a baseline of its own its foot is what is aligned, whatever font draws the glyph.
  '[contain:layout]',
].join(' ')

/**
 * One drawing layer (native text, Twemoji still or animation). Layers are
 * stacked and cross-fade so the box never jumps while art loads; the fade
 * stops under reduced motion.
 */
export const emojiGlyphLayerVariants = cva({
  base: 'transition-opacity duration-[var(--rfr-emoji-glyph-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  variants: {
    visible: {
      true: 'opacity-100',
      false: 'opacity-0',
    },
  },
  defaultVariants: {
    visible: 'false',
  },
})

/** Native glyph layer: drawn as large as the art that fades in over it. */
export const emojiGlyphNativeClass =
  'text-[length:var(--rfr-emoji-glyph-native-size,0.9em)] leading-none'

/** Twemoji still and animation layers, drawn over the native glyph. */
export const emojiGlyphArtClass =
  'pointer-events-none absolute inset-0 size-full select-none object-contain'
