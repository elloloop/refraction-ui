import { afterEach, describe, it, expect, vi } from 'vitest'
import {
  createKeyboardShortcut,
  formatShortcut,
  getAriaKeyShortcuts,
  getShortcutKeys,
  isBehindDialog,
  SANE_DEFAULTS,
} from '../src/keyboard-shortcut.js'
import {
  keyboardShortcutTokens,
  shortcutBadgeStyles,
  shortcutComboStyles,
  shortcutKeyStyles,
  shortcutSeparatorStyles,
} from '../src/keyboard-shortcut.styles.js'

function createKeyEvent(overrides: Partial<KeyboardEvent> = {}): KeyboardEvent {
  return {
    key: 'k',
    ctrlKey: false,
    altKey: false,
    shiftKey: false,
    metaKey: false,
    preventDefault: vi.fn(),
    ...overrides,
  } as unknown as KeyboardEvent
}

describe('createKeyboardShortcut - basic', () => {
  it('leaves the keys to others while it is not ready', () => {
    const onTrigger = vi.fn()
    let ready = false
    const api = createKeyboardShortcut({ keys: ['Escape'], onTrigger, isReady: () => ready })
    const press = () => {
      const event = createKeyEvent({ key: 'Escape' })
      return { handled: api.handler(event), defaultPrevented: vi.mocked(event.preventDefault).mock.calls.length > 0 }
    }
    expect(press()).toEqual({ handled: false, defaultPrevented: false })
    ready = true
    expect(press()).toEqual({ handled: true, defaultPrevented: true })
    expect(onTrigger).toHaveBeenCalledTimes(1)
  })

  it('returns enabled status', () => {
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger: vi.fn() })
    expect(api.enabled).toBe(true)
  })

  it('returns keys', () => {
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger: vi.fn() })
    expect(api.keys).toEqual(['Ctrl', 'K'])
  })

  it('respects enabled=false', () => {
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger: vi.fn(), enabled: false })
    expect(api.enabled).toBe(false)
  })
})

describe('handler', () => {
  it('triggers on matching key combo', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', ctrlKey: true })
    const result = api.handler(event)
    expect(result).toBe(true)
    expect(onTrigger).toHaveBeenCalled()
  })

  it('does not trigger on non-matching key', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'j', ctrlKey: true })
    const result = api.handler(event)
    expect(result).toBe(false)
    expect(onTrigger).not.toHaveBeenCalled()
  })

  it('does not trigger without modifier', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', ctrlKey: false })
    const result = api.handler(event)
    expect(result).toBe(false)
    expect(onTrigger).not.toHaveBeenCalled()
  })

  it('does not trigger when disabled', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger, enabled: false })
    const event = createKeyEvent({ key: 'k', ctrlKey: true })
    const result = api.handler(event)
    expect(result).toBe(false)
    expect(onTrigger).not.toHaveBeenCalled()
  })

  it('calls preventDefault by default', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', ctrlKey: true })
    api.handler(event)
    expect(event.preventDefault).toHaveBeenCalled()
  })

  it('does not preventDefault when disabled', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger, preventDefault: false })
    const event = createKeyEvent({ key: 'k', ctrlKey: true })
    api.handler(event)
    expect(event.preventDefault).not.toHaveBeenCalled()
  })

  it('handles Shift modifier', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Shift', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'K', shiftKey: true })
    const result = api.handler(event)
    expect(result).toBe(true)
  })

  it('handles Alt modifier', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Alt', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', altKey: true })
    const result = api.handler(event)
    expect(result).toBe(true)
  })

  it('handles Meta modifier', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Meta', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', metaKey: true })
    const result = api.handler(event)
    expect(result).toBe(true)
  })

  it('rejects extra modifiers', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', ctrlKey: true, shiftKey: true })
    const result = api.handler(event)
    expect(result).toBe(false)
  })

  it('handles key-only shortcut (no modifier)', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Escape'], onTrigger })
    const event = createKeyEvent({ key: 'Escape' })
    const result = api.handler(event)
    expect(result).toBe(true)
  })

  it('hears Option with a letter on a Mac, which types another character', () => {
    const api = createKeyboardShortcut({ keys: ['Alt', 'N'], onTrigger: vi.fn() })
    expect(api.handler(createKeyEvent({ key: 'Dead', code: 'KeyN', altKey: true }))).toBe(true)
    expect(api.handler(createKeyEvent({ key: 'Dead', code: 'KeyE', altKey: true }))).toBe(false)
  })

  it('hears a sign that needs Shift to be typed, whichever keys the layout asks for', () => {
    const api = createKeyboardShortcut({ keys: ['?'], onTrigger: vi.fn() })
    expect(api.handler(createKeyEvent({ key: '?', shiftKey: true }))).toBe(true)
    expect(api.handler(createKeyEvent({ key: '?' }))).toBe(true)
    expect(api.handler(createKeyEvent({ key: '?', shiftKey: true, ctrlKey: true }))).toBe(false)
  })

  it('still tells a letter from the same letter with Shift', () => {
    const api = createKeyboardShortcut({ keys: ['K'], onTrigger: vi.fn() })
    expect(api.handler(createKeyEvent({ key: 'k' }))).toBe(true)
    expect(api.handler(createKeyEvent({ key: 'K', shiftKey: true }))).toBe(false)
  })

  it('leaves a character on its own to the field it is typed into', () => {
    const field = { tagName: 'TEXTAREA' } as unknown as EventTarget
    const box = { tagName: 'INPUT', type: 'checkbox' } as unknown as EventTarget
    const onTrigger = vi.fn()
    const help = createKeyboardShortcut({ keys: ['?'], onTrigger })
    const typed = createKeyEvent({ key: '?', shiftKey: true, target: field })
    expect(help.handler(typed)).toBe(false)
    expect(typed.preventDefault).not.toHaveBeenCalled()
    expect(help.handler(createKeyEvent({ key: '?', shiftKey: true, target: box }))).toBe(true)
    expect(createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger }).handler(createKeyEvent({ ctrlKey: true, target: field }))).toBe(true)
    expect(createKeyboardShortcut({ keys: ['Escape'], onTrigger }).handler(createKeyEvent({ key: 'Escape', target: field }))).toBe(true)
  })
})

describe('a key that something else has acted on', () => {
  it('is not for the page as well', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Escape'], onTrigger })
    expect(api.handler(createKeyEvent({ key: 'Escape', defaultPrevented: true }))).toBe(false)
    expect(onTrigger).not.toHaveBeenCalled()
  })
})

describe('Mod', () => {
  afterEach(() => vi.unstubAllGlobals())

  it('is Ctrl without a Mac', () => {
    vi.stubGlobal('navigator', { platform: 'Win32', userAgent: '' })
    const api = createKeyboardShortcut({ keys: ['Mod', 'K'], onTrigger: vi.fn() })
    expect(api.handler(createKeyEvent({ ctrlKey: true }))).toBe(true)
    expect(api.handler(createKeyEvent({ metaKey: true }))).toBe(false)
    expect(api.platformDisplay).toBe('Ctrl+K')
  })

  it('is the command key on a Mac', () => {
    vi.stubGlobal('navigator', { platform: 'MacIntel', userAgent: '' })
    const api = createKeyboardShortcut({ keys: ['Mod', 'K'], onTrigger: vi.fn() })
    expect(api.handler(createKeyEvent({ metaKey: true }))).toBe(true)
    expect(api.handler(createKeyEvent({ ctrlKey: true }))).toBe(false)
    expect(api.platformDisplay).toBe('\u2318K')
  })

  it('makes every common action work on both keyboards', () => {
    vi.stubGlobal('navigator', { platform: 'Win32', userAgent: '' })
    const save = createKeyboardShortcut({ keys: SANE_DEFAULTS.save, onTrigger: vi.fn() })
    expect(save.handler(createKeyEvent({ key: 's', ctrlKey: true }))).toBe(true)
    expect(Object.values(SANE_DEFAULTS).flat()).not.toContain('Meta')
  })
})

describe('getShortcutKeys', () => {
  it('reads the keys out of one string', () => {
    expect(getShortcutKeys({ shortcut: 'Alt + N' })).toEqual(['Alt', 'N'])
  })

  it('knows the keys of a common action, and none of an unknown one', () => {
    expect(getShortcutKeys({ action: 'save' })).toEqual(['Mod', 's'])
    expect(getShortcutKeys({ action: 'dance' })).toEqual([])
    expect(getShortcutKeys({})).toEqual([])
  })
})

describe('normalizeKey', () => {
  it.each([
    ['option', { altKey: true, key: 'k' }],
    ['ctrl', { ctrlKey: true, key: 'k' }],
  ])('takes %s for the key that it means', (word, event) => {
    expect(createKeyboardShortcut({ keys: [word, 'k'], onTrigger: vi.fn() }).handler(createKeyEvent(event))).toBe(true)
  })

  it('takes esc for Escape', () => {
    expect(createKeyboardShortcut({ keys: ['esc'], onTrigger: vi.fn() }).handler(createKeyEvent({ key: 'Escape' }))).toBe(true)
  })

  it('normalizes Cmd to Meta', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Cmd', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', metaKey: true })
    expect(api.handler(event)).toBe(true)
  })

  it('normalizes Command to Meta', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Command', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', metaKey: true })
    expect(api.handler(event)).toBe(true)
  })

  it('normalizes Control to Ctrl', () => {
    const onTrigger = vi.fn()
    const api = createKeyboardShortcut({ keys: ['Control', 'K'], onTrigger })
    const event = createKeyEvent({ key: 'k', ctrlKey: true })
    expect(api.handler(event)).toBe(true)
  })
})

describe('getAriaKeyShortcuts', () => {
  it('writes the keys as ARIA names them', () => {
    expect(getAriaKeyShortcuts(['ctrl', 'Shift', 'n'])).toBe('Control+Shift+N')
    expect(getAriaKeyShortcuts(['Esc'])).toBe('Escape')
    expect(getAriaKeyShortcuts([' '])).toBe('Space')
    expect(getAriaKeyShortcuts(['Mod', 'K'])).toBe('Control+K')
    expect(getAriaKeyShortcuts(['Mod', 'K'], true)).toBe('Meta+K')
  })
})

describe('formatShortcut', () => {
  it('formats Ctrl+K', () => {
    expect(formatShortcut(['Ctrl', 'K'], false)).toBe('Ctrl+K')
  })

  it('writes the Windows key as it is printed', () => {
    expect(formatShortcut(['Meta', 'Shift', 'P'], false)).toBe('Win+Shift+P')
    expect(formatShortcut(['Cmd', 'P'], false)).toBe('Win+P')
  })

  it('writes a letter as its capital and leaves a word as it is', () => {
    expect(formatShortcut(['Ctrl', 'k'], false)).toBe('Ctrl+K')
    expect(formatShortcut(['Shift', 'PageUp'], false)).toBe('Shift+PageUp')
  })

  it('formats single key', () => {
    expect(formatShortcut(['Escape'], false)).toBe('Esc')
  })

  it('formats Mac style', () => {
    const result = formatShortcut(['Ctrl', 'K'], true)
    expect(result).toContain('\u2303')
  })

  it('formats Mac Meta as command symbol', () => {
    const result = formatShortcut(['Meta', 'K'], true)
    expect(result).toContain('\u2318')
  })

  it('formats Mac Shift as up arrow', () => {
    const result = formatShortcut(['Shift', 'K'], true)
    expect(result).toContain('\u21E7')
  })

  it('formats Mac Alt as option', () => {
    const result = formatShortcut(['Alt', 'K'], true)
    expect(result).toContain('\u2325')
  })
})

describe('display', () => {
  it('provides display string', () => {
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger: vi.fn() })
    expect(api.display).toBe('Ctrl+K')
  })

  it('provides platformDisplay string', () => {
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger: vi.fn() })
    expect(typeof api.platformDisplay).toBe('string')
    expect(api.platformDisplay.length).toBeGreaterThan(0)
  })
})

describe('badgeAriaProps', () => {
  it('has aria-hidden', () => {
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger: vi.fn() })
    expect(api.badgeAriaProps['aria-hidden']).toBe(true)
  })

  it('has role=presentation', () => {
    const api = createKeyboardShortcut({ keys: ['Ctrl', 'K'], onTrigger: vi.fn() })
    expect(api.badgeAriaProps.role).toBe('presentation')
  })
})

describe('styles', () => {
  it('exports badge styles', () => {
    expect(shortcutBadgeStyles).toContain('inline-flex')
  })

  it('exports key styles', () => {
    expect(shortcutKeyStyles).toContain('inline-flex')
  })

  it('exports separator styles', () => {
    expect(shortcutSeparatorStyles).toContain('hsl(var(--muted-foreground))')
    // The plus sign is as heavy as the keys, whatever the text around it is.
    expect(shortcutSeparatorStyles).toContain('[font-weight:var(--rfr-keyboard-shortcut-font-weight,500)]')
  })

  it('reads every custom property it declares, with the fallback it declares', () => {
    const everyClass = [shortcutBadgeStyles, shortcutComboStyles, shortcutKeyStyles, shortcutSeparatorStyles].join(' ')
    for (const { variable, fallback } of Object.values(keyboardShortcutTokens.tokens)) {
      expect(everyClass).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})

describe('createKeyboardShortcut - one press, one listener', () => {
  it('lets only the older of two act, also without preventDefault', () => {
    const older = vi.fn()
    const newer = vi.fn()
    const event = createKeyEvent({ key: 'Escape' })
    for (const onTrigger of [older, newer]) {
      createKeyboardShortcut({ keys: ['Escape'], onTrigger, preventDefault: false }).handler(event)
    }
    expect([older.mock.calls.length, newer.mock.calls.length]).toEqual([1, 0])
  })

  it('leaves what writes or moves in a text to the field', () => {
    const field = { tagName: 'INPUT', type: 'text' } as unknown as EventTarget
    for (const key of ['ArrowUp', 'Enter', 'Backspace', 'Home']) {
      const onTrigger = vi.fn()
      createKeyboardShortcut({ keys: [key], onTrigger }).handler(createKeyEvent({ key, target: field }))
      expect(onTrigger, key).not.toHaveBeenCalled()
      createKeyboardShortcut({ keys: ['Ctrl', key], onTrigger }).handler(createKeyEvent({ key, ctrlKey: true, target: field }))
      expect(onTrigger, key).toHaveBeenCalledTimes(1)
    }
  })
})

describe('isBehindDialog', () => {
  const own = {} as Node
  const dialog = (holds: boolean) =>
    ({ closest: () => null, contains: (node: Node) => holds && node === own }) as unknown as Element
  const page = (...open: Element[]) => ({ querySelectorAll: () => open }) as unknown as Document

  it('is behind a dialog that opened later', () => {
    expect(isBehindDialog(page(dialog(false)), new Set(), own)).toBe(true)
  })

  it('is not behind one that was open when it began, or that it stands in', () => {
    const before = dialog(false)
    expect(isBehindDialog(page(before), new Set([before]), own)).toBe(false)
    expect(isBehindDialog(page(dialog(true)), new Set(), own)).toBe(false)
  })
})
