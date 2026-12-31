import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * A `…-bg` property takes any colour, may be set on anything around the mascot
 * and holds in every mood. The ones without it are the colours of one mood, as
 * `H S% L%`: `getMascotMoodStyles` writes them on the drawing.
 */
export const mascotTokens: TokenContract = {
  name: 'mascot',
  tokens: {
    width: { variable: '--rfr-mascot-width', fallback: '9rem', description: 'Width of size md; the height follows' },
    widthSm: { variable: '--rfr-mascot-width-sm', fallback: '6rem', description: 'Width of size sm' },
    widthLg: { variable: '--rfr-mascot-width-lg', fallback: '12rem', description: 'Width of size lg' },
    widthXl: { variable: '--rfr-mascot-width-xl', fallback: '16rem', description: 'Width of size xl' },
    border: { variable: '--rfr-mascot-border', fallback: 'hsl(var(--rfr-mascot-stroke, 139 59% 16%))', description: 'Outlines, mouth and closed eyes' },
    borderWidth: { variable: '--rfr-mascot-border-width', fallback: '3px', description: 'Width of the outlines, in a drawing 340 wide' },
    shellBg: { variable: '--rfr-mascot-shell-bg', fallback: 'hsl(var(--rfr-mascot-shell))', description: 'Shell' },
    shellRimBg: { variable: '--rfr-mascot-shell-rim-bg', fallback: 'hsl(var(--rfr-mascot-shell-rim))', description: 'Edge of the shell' },
    bellyBg: { variable: '--rfr-mascot-belly-bg', fallback: 'hsl(var(--rfr-mascot-belly))', description: 'Belly' },
    skinBg: { variable: '--rfr-mascot-skin-bg', fallback: 'hsl(var(--rfr-mascot-skin))', description: 'Head and front legs' },
    backLegBg: { variable: '--rfr-mascot-back-leg-bg', fallback: 'var(--rfr-mascot-skin-d-bg, hsl(var(--rfr-mascot-skin-d)))', description: 'Back legs and tail' },
    skinDBg: { variable: '--rfr-mascot-skin-d-bg', fallback: 'hsl(var(--rfr-mascot-skin-d))', description: 'Deprecated: use `--rfr-mascot-back-leg-bg`.' },
    leafBg: { variable: '--rfr-mascot-leaf-bg', fallback: 'hsl(var(--rfr-mascot-leaf, 138 59% 63%))', description: 'Leaves of the sprout' },
    stemBg: { variable: '--rfr-mascot-stem-bg', fallback: 'color-mix(in srgb, var(--rfr-mascot-leaf-bg, hsl(var(--rfr-mascot-leaf, 138 59% 63%))), black 40%)', description: 'Stem of the sprout' },
    scuteBg: { variable: '--rfr-mascot-scute-bg', fallback: 'hsl(var(--rfr-mascot-scute))', description: 'Plates of the shell' },
    scuteAltBg: { variable: '--rfr-mascot-scute-alt-bg', fallback: 'hsl(var(--rfr-mascot-scute-alt))', description: 'Plates between them' },
    cheekBg: { variable: '--rfr-mascot-cheek-bg', fallback: 'hsl(var(--rfr-mascot-cheek))', description: 'Cheek' },
    eyeBg: { variable: '--rfr-mascot-eye-bg', fallback: 'white', description: 'White of the eyes, and the glint in them' },
    pupilBg: { variable: '--rfr-mascot-pupil-bg', fallback: 'hsl(var(--rfr-mascot-stroke, 139 59% 16%))', description: 'Pupils' },
    shadowBg: { variable: '--rfr-mascot-shadow-bg', fallback: 'hsl(var(--foreground) / 0.12)', description: 'Shadow on the ground' },
    duration: { variable: '--rfr-mascot-duration', fallback: '3s', description: 'One float, up and down' },
    durationSway: { variable: '--rfr-mascot-duration-sway', fallback: 'var(--rfr-mascot-duration, 3s)', description: 'One sway of the sprout, there and back' },
    durationBounce: { variable: '--rfr-mascot-duration-bounce', fallback: '1.2s', description: 'One bounce' },
    durationWave: { variable: '--rfr-mascot-duration-wave', fallback: '1.2s', description: 'One wave of the arm' },

    stroke: { variable: '--rfr-mascot-stroke', fallback: '139 59% 16%', description: 'Outlines, as H S% L%' },
    leaf: { variable: '--rfr-mascot-leaf', fallback: '138 59% 63%', description: 'Leaves, as H S% L%' },
    shell: { variable: '--rfr-mascot-shell', fallback: '138 60% 51%', description: 'Shell in this mood' },
    shellRim: { variable: '--rfr-mascot-shell-rim', fallback: '138 58% 36%', description: 'Edge of the shell in this mood' },
    belly: { variable: '--rfr-mascot-belly', fallback: '138 60% 83%', description: 'Belly in this mood' },
    skin: { variable: '--rfr-mascot-skin', fallback: '138 59% 63%', description: 'Head and front legs in this mood' },
    skinD: { variable: '--rfr-mascot-skin-d', fallback: '138 58% 43%', description: 'Back legs and tail in this mood' },
    scute: { variable: '--rfr-mascot-scute', fallback: '42 100% 62%', description: 'Plates in this mood' },
    scuteAlt: { variable: '--rfr-mascot-scute-alt', fallback: '138 59% 74%', description: 'Plates between them in this mood' },
    cheek: { variable: '--rfr-mascot-cheek', fallback: '26 100% 67%', description: 'Cheek in this mood' },
  },
}

export const mascotVariants = cva({
  base: 'inline-block h-auto max-w-full select-none transition-all duration-[calc(var(--transition-duration,150ms)*2)] motion-reduce:transition-none',
  variants: {
    size: {
      sm: 'w-[var(--rfr-mascot-width-sm,6rem)]',
      md: 'w-[var(--rfr-mascot-width,9rem)]',
      lg: 'w-[var(--rfr-mascot-width-lg,12rem)]',
      xl: 'w-[var(--rfr-mascot-width-xl,16rem)]',
    },
    animation: {
      none: '',
      bounce: 'rfr-mascot-bounce',
      float: 'rfr-mascot-float',
    },
  },
  defaultVariants: {
    size: 'md',
    animation: 'none',
  },
})

/**
 * Colours and motion of the drawing. It goes into the `<svg>` itself, so that a
 * mascot looks right without a stylesheet of its own.
 */
export const mascotStylesheet = `
svg.mascot { fill: none; stroke-linecap: round; stroke-linejoin: round; }
svg.mascot :where(.leaf, .skin-d, .skin, .shell-rim, .shell, .belly, .scute, .ln, .eye-w) {
  stroke: var(--rfr-mascot-border, hsl(var(--rfr-mascot-stroke, 139 59% 16%)));
  stroke-width: var(--rfr-mascot-border-width, 3px);
}
svg.mascot .ground { fill: var(--rfr-mascot-shadow-bg, hsl(var(--foreground) / 0.12)); }
svg.mascot .stem {
  stroke: var(--rfr-mascot-stem-bg, color-mix(in srgb, var(--rfr-mascot-leaf-bg, hsl(var(--rfr-mascot-leaf, 138 59% 63%))), black 40%));
  stroke-width: calc(var(--rfr-mascot-border-width, 3px) * 1.5);
}
svg.mascot .leaf { fill: var(--rfr-mascot-leaf-bg, hsl(var(--rfr-mascot-leaf, 138 59% 63%))); }
svg.mascot .skin-d { fill: var(--rfr-mascot-back-leg-bg, var(--rfr-mascot-skin-d-bg, hsl(var(--rfr-mascot-skin-d)))); }
svg.mascot .skin { fill: var(--rfr-mascot-skin-bg, hsl(var(--rfr-mascot-skin))); }
svg.mascot .shell-rim { fill: var(--rfr-mascot-shell-rim-bg, hsl(var(--rfr-mascot-shell-rim))); }
svg.mascot .shell { fill: var(--rfr-mascot-shell-bg, hsl(var(--rfr-mascot-shell))); }
svg.mascot .belly { fill: var(--rfr-mascot-belly-bg, hsl(var(--rfr-mascot-belly))); }
svg.mascot .scute { stroke-width: calc(var(--rfr-mascot-border-width, 3px) * 0.83); fill: var(--rfr-mascot-scute-bg, hsl(var(--rfr-mascot-scute))); }
svg.mascot .scute.alt { fill: var(--rfr-mascot-scute-alt-bg, hsl(var(--rfr-mascot-scute-alt))); }
svg.mascot .cheek { fill: var(--rfr-mascot-cheek-bg, hsl(var(--rfr-mascot-cheek))); }
svg.mascot :is(.eye-w, .glint) { fill: var(--rfr-mascot-eye-bg, white); }
svg.mascot .pupil { fill: var(--rfr-mascot-pupil-bg, hsl(var(--rfr-mascot-stroke, 139 59% 16%))); }

@keyframes rfrMascotFloat { 50% { transform: translateY(-8px); } }
@keyframes rfrMascotSway { 50% { transform: rotate(4deg); } }
@keyframes rfrMascotWave { 50% { transform: rotate(-18deg); } }
@keyframes rfrMascotBounce {
  0%, 100% { transform: scale(1.02, 0.96); animation-timing-function: cubic-bezier(0, 0, 0.2, 1); }
  50% { transform: translateY(-16px); animation-timing-function: cubic-bezier(0.8, 0, 1, 1); }
}
@media (prefers-reduced-motion: no-preference) {
  svg.mascot.rfr-mascot-float[data-bobbing="true"] .m-bob {
    animation: rfrMascotFloat var(--rfr-mascot-duration, 3s) ease-in-out infinite;
  }
  svg.mascot.rfr-mascot-bounce[data-bobbing="true"] .m-bob {
    animation: rfrMascotBounce var(--rfr-mascot-duration-bounce, 1.2s) infinite;
    transform-origin: 166px 264px;
  }
  svg.mascot:is(.rfr-mascot-float, .rfr-mascot-bounce)[data-sprout="true"] .m-sprout {
    animation: rfrMascotSway var(--rfr-mascot-duration-sway, var(--rfr-mascot-duration, 3s)) ease-in-out infinite;
    transform-origin: 158px 92px;
  }
  svg.mascot[data-waving="true"] .m-wave {
    animation: rfrMascotWave var(--rfr-mascot-duration-wave, 1.2s) ease-in-out infinite;
    transform-origin: 250px 142px;
  }
}
`
