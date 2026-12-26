import { describe, it, expect } from 'vitest'
import { getThemeScript } from '../src/theme-script.js'

/**
 * The inline script string is small enough to assert on directly: storage key,
 * attribute strategy, presence or absence of the matchMedia fall-through. What
 * it decides is asked of the script itself, run against stand-ins.
 */
function run(script: string, stored: string | null, prefersDark: boolean) {
  const asked: string[] = []
  const classes = new Set<string>()
  const documentElement = {
    classList: {
      add: (name: string) => classes.add(name),
      remove: (...names: string[]) => names.forEach((name) => classes.delete(name)),
    },
    style: {},
  }
  const matchMedia = (query: string) => {
    asked.push(query)
    return { matches: prefersDark }
  }
  new Function('localStorage', 'window', 'document', script)(
    { getItem: () => stored },
    { matchMedia },
    { documentElement },
  )
  return { theme: [...classes].join(' '), askedSystem: asked.length > 0 }
}

describe('getThemeScript', () => {
  it('back-compat: positional args produce the original script shape', () => {
    const s = getThemeScript('rfr-theme', 'class')
    expect(s).toContain("localStorage.getItem('rfr-theme')")
    expect(s).toContain("matchMedia('(prefers-color-scheme:dark)')")
    expect(s).toContain("classList.add(t)")
  })

  it('positional args honour custom storageKey', () => {
    const s = getThemeScript('app_theme')
    expect(s).toContain("localStorage.getItem('app_theme')")
  })

  it('positional args honour data-theme attribute strategy', () => {
    const s = getThemeScript('k', 'data-theme')
    expect(s).toContain("setAttribute('data-theme',t)")
    expect(s).not.toContain('classList.add(t)')
  })

  // Issue #317 — options object enables the no-system-fallback path.
  describe('options object with defaultMode / enableSystem (issue #317)', () => {
    it('defaultMode="light" does not ask the system on a first visit', () => {
      const s = getThemeScript({ defaultMode: 'light' })
      expect(run(s, null, true)).toEqual({ theme: 'light', askedSystem: false })
      expect(run(s, 'dark', false)).toEqual({ theme: 'dark', askedSystem: false })
      // No-storage path resolves to 'light'.
      expect(s).toContain("m==='light'?'light':'light'")
    })

    it('defaultMode="dark" does not ask the system on a first visit and falls back to dark', () => {
      const s = getThemeScript({ defaultMode: 'dark' })
      expect(run(s, null, false)).toEqual({ theme: 'dark', askedSystem: false })
      expect(run(s, 'light', true)).toEqual({ theme: 'light', askedSystem: false })
      expect(s).toContain("m==='light'?'light':'dark'")
    })

    it('follows the system for a person who chose it, whatever the default', () => {
      for (const defaultMode of ['light', 'dark', 'system'] as const) {
        const s = getThemeScript({ defaultMode })
        expect(run(s, 'system', true)).toEqual({ theme: 'dark', askedSystem: true })
        expect(run(s, 'system', false)).toEqual({ theme: 'light', askedSystem: true })
      }
    })

    it('enableSystem=false never asks the system, not even for a stored "system"', () => {
      const s = getThemeScript({ defaultMode: 'dark', enableSystem: false })
      expect(run(s, 'system', false)).toEqual({ theme: 'dark', askedSystem: false })
    })

    it('defaultMode="system" + enableSystem=true preserves matchMedia (default behaviour)', () => {
      const s = getThemeScript({ defaultMode: 'system', enableSystem: true })
      expect(s).toContain("matchMedia('(prefers-color-scheme:dark)')")
    })

    it('defaultMode="system" + enableSystem=false drops matchMedia and falls back to light', () => {
      const s = getThemeScript({ defaultMode: 'system', enableSystem: false })
      expect(s).not.toContain('matchMedia')
      expect(s).toContain("m==='light'?'light':'light'")
    })

    it('options object still honours storageKey + attribute', () => {
      const s = getThemeScript({
        storageKey: 'my-app-theme',
        attribute: 'data-theme',
        defaultMode: 'light',
      })
      expect(s).toContain("localStorage.getItem('my-app-theme')")
      expect(s).toContain("setAttribute('data-theme',t)")
    })

    it('defaults match the original behaviour when called with empty options', () => {
      const s = getThemeScript({})
      expect(s).toContain("localStorage.getItem('rfr-theme')")
      expect(s).toContain('matchMedia')
      expect(s).toContain('classList.add(t)')
    })
  })

  it('always sets colorScheme so native form controls track the theme', () => {
    expect(getThemeScript()).toContain('d.style.colorScheme=t')
    expect(getThemeScript({ defaultMode: 'light' })).toContain('d.style.colorScheme=t')
  })

  it('wraps the body in a try/catch so SSR pages with broken localStorage still paint', () => {
    expect(getThemeScript()).toContain('try{')
    expect(getThemeScript()).toContain('}catch(e){}')
  })
})
