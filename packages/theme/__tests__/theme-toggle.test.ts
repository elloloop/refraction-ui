import { describe, expect, it } from 'vitest'
import { buttonTokens } from '../../button/src/button.styles.js'
import { menuTokens } from '../../dropdown-menu/src/dropdown-menu.styles.js'
import { iconButtonTokens } from '../../icon-button/src/icon-button.styles.js'
import { segmentedControlTokens } from '../../segmented-control/src/segmented-control.styles.js'
import * as styles from '../src/theme-toggle.styles.js'
import { themeModeForKey, themeModes } from '../src/theme-toggle.js'

const { themeToggleTokens, themeToggleItemVariants, ...rest } = styles
const classes = [...(['true', 'false'] as const).map((checked) => themeToggleItemVariants({ checked })), ...Object.values(rest)].join(' ')
const plain = (text: string) => text.replaceAll('_', '').replaceAll(' ', '')

describe('themeToggleTokens', () => {
  it.each(Object.entries(themeToggleTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-theme-toggle-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('reads what its relatives read, with the fallbacks they declare', () => {
    const shared = [buttonTokens, menuTokens, iconButtonTokens, segmentedControlTokens].flatMap(({ tokens }) => Object.values(tokens))
    const read = new Set([...classes.matchAll(/--rfr-(?!theme-toggle-)[\w-]+/g)].map(([name]) => name))
    expect(read.size).toBeGreaterThan(20)
    for (const name of read) {
      const token = shared.find(({ variable }) => variable === name)
      expect(token, name).toBeDefined()
      expect(plain(classes)).toContain(plain(`var(${name},${token!.fallback})`))
    }
  })

  it('stops its motion for those who asked for less', () => {
    expect(themeToggleItemVariants()).toContain('motion-reduce:transition-none')
    expect(styles.themeToggleTriggerClass).toContain('motion-reduce:transition-none')
    expect(styles.themeToggleMenuClass).toContain('motion-reduce:animate-none')
  })
})

describe('themeModeForKey', () => {
  it('offers light, dark and system', () => {
    expect(themeModes.map(({ value }) => value)).toEqual(['light', 'dark', 'system'])
  })

  it.each([
    ['light', 'ArrowRight', 'dark'],
    ['light', 'ArrowDown', 'dark'],
    ['system', 'ArrowRight', 'light'],
    ['light', 'ArrowLeft', 'system'],
    ['dark', 'ArrowUp', 'light'],
    ['system', 'Home', 'light'],
    ['light', 'End', 'system'],
    ['light', 'Enter', undefined],
    ['light', 'a', undefined],
  ] as const)('from %s, %s chooses %s', (mode, key, next) => {
    expect(themeModeForKey(mode, key)).toBe(next)
  })

  it('goes the way an arrow points where the text runs from right to left', () => {
    expect(themeModeForKey('light', 'ArrowLeft', { rtl: true })).toBe('dark')
    expect(themeModeForKey('light', 'ArrowRight', { rtl: true })).toBe('system')
    expect(themeModeForKey('light', 'ArrowDown', { rtl: true })).toBe('dark')
  })
})
