import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { CSS_STORAGE_KEY, STORAGE_KEY, STYLE_ID } from './before-first-paint'
import { chooseCustomTheme, chooseSiteTheme, customThemeCSS, restoreSiteTheme } from './site-theme'
import { readThemeCSS } from './theme-css'

const pasted = `:root {
  /* --primary: 1 1% 1%; the old one */
  --primary: 12 80% 40%;
  --font-sans: 'Lora', serif
}
.dark { --primary: 12 80% 70%; }`

const drawn = () => document.getElementById(STYLE_ID)?.textContent ?? ''

beforeEach(() => vi.stubGlobal('matchMedia', () => ({ matches: true })))

afterEach(() => {
  chooseSiteTheme('refraction')
  localStorage.clear()
  vi.unstubAllGlobals()
})

describe('readThemeCSS', () => {
  it('keeps dark apart, and leaves out what is in a comment', () => {
    expect(readThemeCSS(pasted)).toEqual({
      light: { '--primary': '12 80% 40%', '--font-sans': "'Lora', serif" },
      dark: { '--primary': '12 80% 70%' },
    })
  })

  it('reads lines without a block around them', () => {
    expect(readThemeCSS('--radius: 1rem;\n--ring: 1 2% 3%').light).toEqual({ '--radius': '1rem', '--ring': '1 2% 3%' })
  })
})

describe('a pasted theme', () => {
  it('is still drawn when another page restores the theme of the site', () => {
    chooseCustomTheme(pasted)
    document.getElementById(STYLE_ID)?.remove()
    restoreSiteTheme({ clear: true })
    expect(drawn()).toMatch(/:root:root \{\n {2}--primary: 12 80% 40%;/)
    expect(drawn()).toMatch(/:root\.dark \{\n {2}--primary: 12 80% 70%;/)
    expect(localStorage.getItem(CSS_STORAGE_KEY)).toBe(drawn())
    expect(customThemeCSS()).toBe(pasted)
  })

  it('wins over what the playground has left on the page', () => {
    document.documentElement.style.setProperty('--primary', '1 1% 1%')
    chooseCustomTheme(pasted)
    expect(document.documentElement.style.getPropertyValue('--primary')).toBe('')
  })

  it('gives way to a theme that is chosen after it', () => {
    chooseCustomTheme(pasted)
    chooseSiteTheme('luxe')
    expect(localStorage.getItem(STORAGE_KEY)).toBe('luxe')
    expect(drawn()).not.toContain('12 80% 40%')
    expect(customThemeCSS()).toBe('')
  })
})
