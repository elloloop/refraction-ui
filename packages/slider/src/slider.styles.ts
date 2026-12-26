import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a slider reads. A brand sets any of them; each falls back to the theme's tokens. */
export const sliderTokens: TokenContract = {
  name: 'slider',
  tokens: {
    height: { variable: '--rfr-slider-height', fallback: '1.25rem', description: 'Height of the area that takes the pointer. A finger gets 2.5rem or more' },
    'track-bg': { variable: '--rfr-slider-track-bg', fallback: 'hsl(var(--muted-foreground)/0.25)', description: 'Track after the thumb' },
    'track-bg-filled': { variable: '--rfr-slider-track-bg-filled', fallback: 'hsl(var(--primary))', description: 'Track up to the thumb' },
    'track-height': { variable: '--rfr-slider-track-height', fallback: '0.375rem', description: 'Height of the track' },
    'track-radius': { variable: '--rfr-slider-track-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the track' },
    'thumb-bg': { variable: '--rfr-slider-thumb-bg', fallback: 'hsl(var(--background))', description: 'Fill of the thumb' },
    'thumb-border': { variable: '--rfr-slider-thumb-border', fallback: 'hsl(var(--primary))', description: 'Outline of the thumb' },
    'thumb-border-width': { variable: '--rfr-slider-thumb-border-width', fallback: '2px', description: 'Outline width of the thumb' },
    'thumb-size': { variable: '--rfr-slider-thumb-size', fallback: '1.125rem', description: 'Width and height of the thumb' },
    'thumb-radius': { variable: '--rfr-slider-thumb-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the thumb' },
    'thumb-shadow': { variable: '--rfr-slider-thumb-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the thumb' },
    'thumb-shadow-hover': { variable: '--rfr-slider-thumb-shadow-hover', fallback: '0 0 0 5px hsl(var(--primary)/0.12)', description: 'Halo of the thumb under the pointer' },
    'thumb-shadow-active': { variable: '--rfr-slider-thumb-shadow-active', fallback: '0 0 0 7px hsl(var(--primary)/0.2)', description: 'Halo of the thumb while it is dragged' },
    ring: { variable: '--rfr-slider-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-slider-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the halo takes to grow' },
    'disabled-opacity': { variable: '--rfr-slider-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

/**
 * How far the slider is, from 0 to 1. The adapter keeps it up to date in the
 * input's `style`, and the fill of the track ends there.
 */
export const sliderFillProperty = '--slider-fill'

// A browser draws the track and the thumb as pseudo-elements with names of its
// own, and drops a rule that names one it does not know. So each class is here
// twice: once for WebKit and Blink, once for Gecko.
const track = [
  '[&::-webkit-slider-runnable-track]:h-[var(--rfr-slider-track-height,0.375rem)] [&::-webkit-slider-runnable-track]:rounded-[var(--rfr-slider-track-radius,var(--radius-pill,9999px))] [&::-webkit-slider-runnable-track]:[background:var(--slider-track)]',
  '[&::-moz-range-track]:h-[var(--rfr-slider-track-height,0.375rem)] [&::-moz-range-track]:rounded-[var(--rfr-slider-track-radius,var(--radius-pill,9999px))] [&::-moz-range-track]:[background:var(--slider-track)]',
].join(' ')

// WebKit puts the thumb at the top of the track, so it is moved up by half of
// what it is higher than the track.
const thumb = [
  '[&::-webkit-slider-thumb]:mt-[calc((var(--rfr-slider-track-height,0.375rem)_-_var(--rfr-slider-thumb-size,1.125rem))_/_2)] [&::-webkit-slider-thumb]:size-[var(--rfr-slider-thumb-size,1.125rem)] [&::-webkit-slider-thumb]:appearance-none [&::-webkit-slider-thumb]:rounded-[var(--rfr-slider-thumb-radius,var(--radius-pill,9999px))] [&::-webkit-slider-thumb]:border-[length:var(--rfr-slider-thumb-border-width,2px)] [&::-webkit-slider-thumb]:border-solid [&::-webkit-slider-thumb]:border-[color:var(--rfr-slider-thumb-border,hsl(var(--primary)))] [&::-webkit-slider-thumb]:bg-[var(--rfr-slider-thumb-bg,hsl(var(--background)))] [&::-webkit-slider-thumb]:[box-shadow:var(--slider-thumb-shadow)] [&::-webkit-slider-thumb]:transition-shadow [&::-webkit-slider-thumb]:duration-[var(--rfr-slider-duration,var(--transition-duration,150ms))] motion-reduce:[&::-webkit-slider-thumb]:transition-none focus-visible:[&::-webkit-slider-thumb]:[outline:2px_solid_var(--rfr-slider-ring,hsl(var(--ring)))] focus-visible:[&::-webkit-slider-thumb]:[outline-offset:2px]',
  '[&::-moz-range-thumb]:box-border [&::-moz-range-thumb]:size-[var(--rfr-slider-thumb-size,1.125rem)] [&::-moz-range-thumb]:rounded-[var(--rfr-slider-thumb-radius,var(--radius-pill,9999px))] [&::-moz-range-thumb]:border-[length:var(--rfr-slider-thumb-border-width,2px)] [&::-moz-range-thumb]:border-solid [&::-moz-range-thumb]:border-[color:var(--rfr-slider-thumb-border,hsl(var(--primary)))] [&::-moz-range-thumb]:bg-[var(--rfr-slider-thumb-bg,hsl(var(--background)))] [&::-moz-range-thumb]:[box-shadow:var(--slider-thumb-shadow)] [&::-moz-range-thumb]:transition-shadow [&::-moz-range-thumb]:duration-[var(--rfr-slider-duration,var(--transition-duration,150ms))] motion-reduce:[&::-moz-range-thumb]:transition-none focus-visible:[&::-moz-range-thumb]:[outline:2px_solid_var(--rfr-slider-ring,hsl(var(--ring)))] focus-visible:[&::-moz-range-thumb]:[outline-offset:2px]',
].join(' ')

export const sliderVariants = cva({
  base: [
    // `:where()` keeps the size weaker than any class a consumer adds.
    'block [:where(&)]:h-[var(--rfr-slider-height,1.25rem)] [@media(pointer:coarse)]:[:where(&)]:h-[max(2.5rem,var(--rfr-slider-height,1.25rem))] [:where(&)]:w-full min-w-0 cursor-pointer appearance-none bg-transparent focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-[var(--rfr-slider-disabled-opacity,var(--disabled-opacity,0.5))]',
    // The middle of the thumb goes from half its width to half its width
    // before the end, so the fill ends there and not at the bare share.
    '[--slider-to:right] rtl:[--slider-to:left] [--slider-end:calc(var(--rfr-slider-thumb-size,1.125rem)_/_2_+_(100%_-_var(--rfr-slider-thumb-size,1.125rem))_*_var(--slider-fill,0))] [--slider-track:linear-gradient(to_var(--slider-to),var(--rfr-slider-track-bg-filled,hsl(var(--primary)))_var(--slider-end),var(--rfr-slider-track-bg,hsl(var(--muted-foreground)/0.25))_var(--slider-end))]',
    '[--slider-thumb-shadow:var(--rfr-slider-thumb-shadow,var(--shadow-sm))] enabled:hover:[--slider-thumb-shadow:var(--rfr-slider-thumb-shadow-hover,0_0_0_5px_hsl(var(--primary)/0.12))] enabled:active:[--slider-thumb-shadow:var(--rfr-slider-thumb-shadow-active,0_0_0_7px_hsl(var(--primary)/0.2))]',
    track,
    thumb,
  ].join(' '),
})
