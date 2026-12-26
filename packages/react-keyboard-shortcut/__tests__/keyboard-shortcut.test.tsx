import { afterEach, describe, it, expect, vi } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import {
  KeyboardShortcut,
  ShortcutBadge,
  ShortcutContext,
  ShortcutHint,
  ShortcutListener,
} from '../src/keyboard-shortcut.js'

afterEach(() => vi.unstubAllGlobals())

describe('ShortcutBadge (React SSR)', () => {
  it('writes the same markup on every server, so a Mac can take it over', () => {
    const badge = React.createElement(ShortcutBadge, { keys: ['Meta', 'K'] })
    vi.stubGlobal('navigator', { platform: 'MacIntel', userAgent: '' })
    const onMac = renderToString(badge)
    vi.stubGlobal('navigator', { platform: 'Linux x86_64', userAgent: '' })
    expect(onMac).toBe(renderToString(badge))
    expect(onMac).toContain('>Win</span>')
  })

  it('renders a kbd element with presentation ARIA', () => {
    const html = renderToString(React.createElement(ShortcutBadge, { keys: ['Ctrl', 'K'] }))
    expect(html).toContain('<kbd')
    expect(html).toContain('aria-hidden="true"')
    expect(html).toContain('role="presentation"')
  })

  it('renders each key as a styled span joined by a + separator', () => {
    const html = renderToString(
      React.createElement(ShortcutBadge, { keys: ['Ctrl', 'K'], platform: false }),
    )
    expect(html).toContain('Ctrl')
    expect(html).toContain('>+</span>')
    expect(html).toContain('>K</span>')
  })

  it('uppercases single-character keys for display', () => {
    const html = renderToString(
      React.createElement(ShortcutBadge, { keys: ['Meta', 's'], platform: false }),
    )
    expect(html).toContain('>Win</span>')
    expect(html).toContain('>S</span>')
  })

  it('writes the main modifier of the keyboard for Mod', () => {
    const html = renderToString(
      React.createElement(ShortcutBadge, { keys: ['Mod', 'K'], platform: false }),
    )
    expect(html).toContain('>Ctrl</span>')
  })

  it('shows the keys of the keyboard that is asked for, whoever reads', () => {
    const badge = (platform: 'apple' | 'other') =>
      renderToString(React.createElement(ShortcutBadge, { keys: ['Mod', 'K'], platform }))
    expect(badge('apple')).toContain('>\u2318K</span>')
    vi.stubGlobal('navigator', { platform: 'MacIntel', userAgent: '' })
    expect(badge('other')).toContain('>Ctrl</span>')
  })

  it('is a picture beside words, and speaks for itself with a label', () => {
    const badge = (semanticLabel?: string) =>
      renderToString(React.createElement(ShortcutBadge, { keys: ['Mod', 'K'], semanticLabel }))
    expect(badge()).toContain('aria-hidden="true"')
    expect(badge('Control K')).toContain('role="img" aria-label="Control K"')
    expect(badge('Control K')).not.toContain('aria-hidden')
  })

  it('renders known keys with their display aliases', () => {
    const html = renderToString(
      React.createElement(ShortcutBadge, { keys: ['Escape'], platform: false }),
    )
    expect(html).toContain('>Esc</span>')
  })

  it('appends a custom className to the kbd', () => {
    const html = renderToString(
      React.createElement(ShortcutBadge, { keys: ['Ctrl'], className: 'my-badge' }),
    )
    expect(html).toContain('my-badge')
    // Default styles are preserved alongside the custom class.
    expect(html).toContain('[font-family:var(--rfr-keyboard-shortcut-font-family,')
  })
})

describe('ShortcutHint (React SSR)', () => {
  it('renders nothing when hints are hidden (default context)', () => {
    const html = renderToString(React.createElement(ShortcutHint, { shortcut: 'Ctrl+K' }))
    expect(html).toBe('')
  })

  it('renders the badge inside a positioned wrapper when hints are shown', () => {
    const html = renderToString(
      React.createElement(
        ShortcutContext.Provider,
        { value: true },
        React.createElement(ShortcutHint, { shortcut: 'Ctrl+K', platform: false }),
      ),
    )
    expect(html).toContain('pointer-events-none')
    // The end of the line, also where the text runs from right to left.
    expect(html).toContain('end-2')
    expect(html).toContain('<kbd')
    expect(html).toContain('>Ctrl</span>')
    expect(html).toContain('>K</span>')
  })

  it('resolves keys from a SANE_DEFAULTS action name', () => {
    const html = renderToString(
      React.createElement(
        ShortcutContext.Provider,
        { value: true },
        React.createElement(ShortcutHint, { action: 'save', platform: false }),
      ),
    )
    // SANE_DEFAULTS.save is ['Mod', 's'].
    expect(html).toContain('>Ctrl</span>')
    expect(html).toContain('>S</span>')
  })

  it('renders nothing for an unknown action with no explicit shortcut', () => {
    const html = renderToString(
      React.createElement(
        ShortcutContext.Provider,
        { value: true },
        React.createElement(ShortcutHint, { action: 'not-a-real-action' }),
      ),
    )
    expect(html).toBe('')
  })

  it('prefers an explicit shortcut over an action', () => {
    const html = renderToString(
      React.createElement(
        ShortcutContext.Provider,
        { value: true },
        React.createElement(ShortcutHint, { shortcut: 'Ctrl+P', action: 'save', platform: false }),
      ),
    )
    expect(html).toContain('>Ctrl</span>')
    expect(html).toContain('>P</span>')
    expect(html).not.toContain('>S</span>')
  })
})

it('KeyboardShortcut is the old name of ShortcutListener', () => {
  expect(KeyboardShortcut).toBe(ShortcutListener)
})

describe('KeyboardShortcut (React SSR)', () => {
  it('renders nothing — it is an invisible global listener by design', () => {
    // KeyboardShortcut attaches its keydown listener in useEffect and returns
    // null from render. SSR never runs effects, so the honest contract here
    // is "no markup, and no crash without a document".
    const html = renderToString(
      React.createElement(KeyboardShortcut, { keys: ['Meta', 'k'], onTrigger: () => {} }),
    )
    expect(html).toBe('')
  })

  it('renders nothing even when disabled', () => {
    const html = renderToString(
      React.createElement(KeyboardShortcut, {
        keys: ['Meta', 'k'],
        onTrigger: () => {},
        enabled: false,
      }),
    )
    expect(html).toBe('')
  })
})
