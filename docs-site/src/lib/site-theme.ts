import { useSyncExternalStore } from 'react'
import { DEFAULT_THEME, THEMES, generateThemeCSS } from '@refraction-ui/tailwind-config'
import { CSS_STORAGE_KEY, STORAGE_KEY, STYLE_ID } from './before-first-paint'

export const siteThemes = Object.entries(THEMES).map(([key, theme]) => ({ key, name: theme.displayName, theme }))

const listeners = new Set<() => void>()
let current = DEFAULT_THEME

/** Stronger than the defaults in globals.css, whichever of the two loads last. */
const cssOf = (key: string) =>
  key === DEFAULT_THEME
    ? ''
    : generateThemeCSS(THEMES[key]).replace(':root {', ':root:root {').replace('.dark {', ':root.dark {')

function stored() {
  try {
    const key = localStorage.getItem(STORAGE_KEY)
    return key && THEMES[key] ? key : DEFAULT_THEME
  } catch {
    return DEFAULT_THEME
  }
}

/** The theme pages write their colours on <html>, where they would win over any theme. */
function clearInlineColours() {
  const { style } = document.documentElement
  for (const name of Array.from(style)) if (name.startsWith('--')) style.removeProperty(name)
}

function draw(key: string) {
  let element = document.getElementById(STYLE_ID)
  if (!element) {
    element = document.createElement('style')
    element.id = STYLE_ID
    document.head.append(element)
  }
  const css = cssOf(key)
  if (element.textContent !== css) element.textContent = css
  current = key
  listeners.forEach((listener) => listener())
}

/** Draws the stored theme. `clear` removes what the theme pages have left behind. */
export function restoreSiteTheme({ clear = false } = {}) {
  const key = stored()
  if (clear) clearInlineColours()
  draw(key)
  try {
    localStorage.setItem(CSS_STORAGE_KEY, cssOf(key))
  } catch {
    // Without storage the theme lasts until the page is left.
  }
}

export function chooseSiteTheme(key: string) {
  if (!THEMES[key]) return
  try {
    localStorage.setItem(STORAGE_KEY, key)
    localStorage.setItem(CSS_STORAGE_KEY, cssOf(key))
  } catch {
    // Without storage the theme lasts until the page is left.
  }
  sweep(() => {
    clearInlineColours()
    draw(key)
  })
}

/** Lets the change cross the page as a slanted edge, where the browser can and the reader allows it. */
export function sweep(change: () => void) {
  const still = window.matchMedia('(prefers-reduced-motion: reduce)').matches
  if (still || !document.startViewTransition) return change()
  const root = document.documentElement
  root.dataset.sweep = ''
  document.startViewTransition(change).finished.finally(() => delete root.dataset.sweep)
}

const subscribe = (listener: () => void) => {
  listeners.add(listener)
  return () => listeners.delete(listener)
}

export const useSiteTheme = () =>
  useSyncExternalStore(
    subscribe,
    () => current,
    () => DEFAULT_THEME,
  )

/** What a sample of a theme needs to look like it, light and dark. */
const sampleColours = [
  '--background',
  '--foreground',
  '--card',
  '--primary',
  '--primary-foreground',
  '--primary-text',
  '--muted',
  '--muted-foreground',
  '--border',
  '--chart-1',
  '--chart-2',
  '--chart-3',
  '--chart-4',
  '--chart-5',
]

/** Lets any element with `data-theme-sample="luxe"` draw in that theme, whatever the page's is. */
export const themeSamplesCSS = siteThemes
  .map(({ key, theme }) => {
    const pick = (colours: Record<string, string>) =>
      sampleColours.filter((name) => colours[name]).map((name) => `${name}:${colours[name]}`)
    const shape = [
      `--font-sans:${theme.fonts.sans}`,
      `--font-heading:${theme.fonts.heading}`,
      `--heading-weight:${theme.headingWeight}`,
      `--heading-letter-spacing:${theme.headingLetterSpacing}`,
      `--button-radius:${theme.buttonRadius}`,
      `--card-radius:${theme.cardRadius}`,
    ]
    return `[data-theme-sample="${key}"]{${[...pick(theme.colors.light), ...shape].join(';')}}.dark [data-theme-sample="${key}"]{${pick(theme.colors.dark).join(';')}}`
  })
  .join('')
