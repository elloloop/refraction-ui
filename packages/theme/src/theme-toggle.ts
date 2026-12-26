import { directionOf, nextChoice, placeBeside } from '@refraction-ui/shared'
import type { ThemeMode } from './theme-machine.js'

export type ThemeIcon = 'sun' | 'moon' | 'monitor'

/** The words of a theme toggle. */
export interface ThemeToggleLabels extends Record<ThemeMode, string> {
  /** What is chosen here, for a screen reader. */
  theme: string
  /** The name of the button of the `dropdown` look. */
  toggle: string
}

export const themeToggleLabels: ThemeToggleLabels = {
  theme: 'Theme',
  toggle: 'Toggle theme',
  light: 'Light',
  dark: 'Dark',
  system: 'System',
}

/** What a theme toggle offers, in the order it shows it. */
export const themeModes: readonly { value: ThemeMode; label: string; icon: ThemeIcon }[] = [
  { value: 'light', label: themeToggleLabels.light, icon: 'sun' },
  { value: 'dark', label: themeToggleLabels.dark, icon: 'moon' },
  { value: 'system', label: themeToggleLabels.system, icon: 'monitor' },
]

/** The mode a key chooses in the segmented toggle, which runs from right to left with `rtl`; undefined for a key that chooses none. */
export function themeModeForKey(mode: ThemeMode, key: string, { rtl }: { rtl?: boolean } = {}): ThemeMode | undefined {
  const next = nextChoice(key, themeModes.findIndex(({ value }) => value === mode), themeModes.length, { rtl })
  return next === undefined ? undefined : themeModes[next].value
}

/** Gap between the button and its menu, in px. */
const OFFSET = 4

/**
 * What the toggle's menu does once it is on the page: it stays inside the
 * window, starts at the chosen row, and has one highlight, the focus, that
 * pointer and keyboard both move. Call it when the menu has opened; the
 * function it returns undoes it. `close` takes the menu away.
 */
export function openThemeMenu(menu: HTMLElement, trigger: HTMLElement, close: () => void): () => void {
  const place = () => {
    // The menu is placed within its parent, so that it moves with the page.
    const parent = menu.offsetParent ?? document.documentElement
    const home = parent.getBoundingClientRect()
    menu.style.maxHeight = ''
    const { side, top, left, maxHeight, transformOrigin } = placeBeside({
      trigger: trigger.getBoundingClientRect(),
      content: { width: menu.offsetWidth, height: menu.offsetHeight },
      viewport: { width: window.innerWidth, height: window.innerHeight },
      side: 'bottom',
      align: 'end',
      direction: directionOf(trigger),
      offset: OFFSET,
    })
    menu.dataset.side = side
    menu.style.top = `${top - home.top - parent.clientTop}px`
    menu.style.left = `${left - home.left - parent.clientLeft}px`
    menu.style.maxHeight = maxHeight === undefined ? '' : `${maxHeight}px`
    menu.style.transformOrigin = transformOrigin
  }

  const rows = () => Array.from(menu.querySelectorAll<HTMLElement>('[role="menuitemradio"]'))

  const onKeyDown = (event: KeyboardEvent) => {
    if (event.key === 'Escape') {
      event.preventDefault()
      close()
      trigger.focus()
      return
    }
    if (event.key === 'Tab') {
      // The browser goes on from the button, before the menu is gone.
      trigger.focus()
      close()
      return
    }
    // A menu runs down, so the other two arrows are not for it.
    if (event.key === 'ArrowLeft' || event.key === 'ArrowRight') return
    const all = rows()
    const next = nextChoice(event.key, all.indexOf(document.activeElement as HTMLElement), all.length)
    if (next === undefined) return
    event.preventDefault()
    all[next]?.focus()
  }

  // Only a move counts: a menu that opens under a resting pointer stays at the chosen row.
  const onPointerMove = (event: Event) => {
    const row = rows().find((each) => each.contains(event.target as Node))
    if (row && row !== document.activeElement) row.focus({ preventScroll: true })
  }

  const onPointerDown = (event: Event) => {
    const target = event.target as Node
    if (!menu.contains(target) && !trigger.contains(target)) close()
  }

  place()
  const all = rows()
  const chosen = all.find((row) => row.getAttribute('aria-checked') === 'true') ?? all[0]
  chosen?.focus({ preventScroll: true })
  menu.addEventListener('keydown', onKeyDown)
  menu.addEventListener('pointermove', onPointerMove)
  document.addEventListener('pointerdown', onPointerDown)
  window.addEventListener('resize', place)
  return () => {
    menu.removeEventListener('keydown', onKeyDown)
    menu.removeEventListener('pointermove', onPointerMove)
    document.removeEventListener('pointerdown', onPointerDown)
    window.removeEventListener('resize', place)
  }
}
