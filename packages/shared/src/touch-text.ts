/**
 * The text size on a touch screen of what a person types into or picks from:
 * never under 16px, whatever the theme's sizes are, because a phone's browser
 * zooms the page into a smaller one as soon as it has the focus. The control
 * keeps its height. `--input-touch-font-size` sets another least size.
 *
 * Every text control has this class, beside the class of its own size. One
 * that has a size of its own says it once more in `--typed-text-size`, so that a
 * larger size stays; one that takes the size of its frame needs nothing else.
 */
export const touchTextClass =
  '[@media(pointer:coarse)]:text-[length:max(var(--input-touch-font-size,16px),var(--typed-text-size,1em))]'
