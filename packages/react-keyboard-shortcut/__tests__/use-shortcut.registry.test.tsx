// @vitest-environment jsdom
import { describe, it, expect, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { globalShortcutRegistry } from '@refraction-ui/keyboard-shortcut'
import { ShortcutListener, useShortcut, type UseShortcutOptions } from '../src/keyboard-shortcut.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let root: Root | undefined

function Registered(props: UseShortcutOptions) {
  useShortcut(props)
  return null
}

async function render(ui: React.ReactNode) {
  if (!root) {
    const host = document.createElement('div')
    document.body.appendChild(host)
    root = createRoot(host)
  }
  await act(async () => {
    root!.render(ui)
  })
}

afterEach(async () => {
  if (root) await act(async () => root!.unmount())
  root = undefined
  document.body.replaceChildren()
})

describe('useShortcut registry listing', () => {
  it('registers an explicit description and group, and unregisters on unmount', async () => {
    await render(
      <Registered shortcut="Ctrl+B" description="Bold" group="Formatting" onTrigger={() => {}} />,
    )
    expect(globalShortcutRegistry.getSnapshot()).toEqual([
      { id: 'b+ctrl', keys: ['Ctrl', 'B'], description: 'Bold', group: 'Formatting' },
    ])
    await render(null)
    expect(globalShortcutRegistry.getSnapshot()).toEqual([])
  })

  it('falls back to the SANE_DEFAULTS description and group for an action', async () => {
    await render(<Registered action="save" onTrigger={() => {}} />)
    expect(globalShortcutRegistry.getSnapshot()).toEqual([
      { id: 'mod+s', keys: ['Mod', 's'], description: 'Save', group: 'General' },
    ])
  })

  it('lets an explicit description override the action default', async () => {
    await render(<Registered action="save" description="Save draft" onTrigger={() => {}} />)
    expect(globalShortcutRegistry.getSnapshot()[0]).toMatchObject({
      description: 'Save draft',
      group: 'General',
    })
  })

  it('re-lists a changed description without dropping the shortcut', async () => {
    const onTrigger = vi.fn()
    await render(<Registered shortcut="Ctrl+B" description="Bold" onTrigger={onTrigger} />)
    await render(<Registered shortcut="Ctrl+B" description="Toggle bold" onTrigger={onTrigger} />)
    expect(globalShortcutRegistry.getSnapshot()).toEqual([
      { id: 'b+ctrl', keys: ['Ctrl', 'B'], description: 'Toggle bold' },
    ])
    document.dispatchEvent(new KeyboardEvent('keydown', { key: 'b', ctrlKey: true }))
    expect(onTrigger).toHaveBeenCalledTimes(1)
  })

  it('calls the newest callback without listing the shortcut again', async () => {
    const old = vi.fn()
    const latest = vi.fn()
    await render(<Registered shortcut="Ctrl+B" description="Bold" onTrigger={old} />)
    await render(<Registered shortcut="Ctrl+B" description="Bold" onTrigger={latest} />)
    document.dispatchEvent(new KeyboardEvent('keydown', { key: 'b', ctrlKey: true }))
    expect(old).not.toHaveBeenCalled()
    expect(latest).toHaveBeenCalledTimes(1)
  })

  it('does not list a disabled shortcut', async () => {
    await render(<Registered shortcut="Ctrl+B" description="Bold" enabled={false} onTrigger={() => {}} />)
    expect(globalShortcutRegistry.getSnapshot()).toEqual([])
  })

  it('keeps a second component’s registration when the first one unmounts', async () => {
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => {})
    await render(
      <>
        <Registered key="a" shortcut="Ctrl+K" description="Old search" onTrigger={() => {}} />
        <Registered key="b" shortcut="Ctrl+K" description="Search" onTrigger={() => {}} />
      </>,
    )
    await render(<Registered key="b" shortcut="Ctrl+K" description="Search" onTrigger={() => {}} />)
    expect(globalShortcutRegistry.getSnapshot()).toEqual([
      { id: 'ctrl+k', keys: ['Ctrl', 'K'], description: 'Search' },
    ])
    warn.mockRestore()
  })
})

describe('ShortcutListener', () => {
  const press = (init: KeyboardEventInit) =>
    document.dispatchEvent(new KeyboardEvent('keydown', { bubbles: true, cancelable: true, ...init }))

  it('calls the latest onTrigger when its keys are pressed, while enabled', async () => {
    const first = vi.fn()
    const second = vi.fn()
    await render(<ShortcutListener keys={['Mod', 'K']} onTrigger={first} />)
    press({ key: 'k', ctrlKey: true })
    expect(first).toHaveBeenCalledTimes(1)

    await render(<ShortcutListener keys={['Mod', 'K']} onTrigger={second} />)
    press({ key: 'k', ctrlKey: true })
    expect(first).toHaveBeenCalledTimes(1)
    expect(second).toHaveBeenCalledTimes(1)

    await render(<ShortcutListener keys={['Mod', 'K']} onTrigger={second} enabled={false} />)
    press({ key: 'k', ctrlKey: true })
    expect(second).toHaveBeenCalledTimes(1)
  })

  it('is listed only with a description', async () => {
    await render(<ShortcutListener keys={['Mod', 'K']} onTrigger={() => {}} />)
    expect(globalShortcutRegistry.getSnapshot()).toEqual([])
    await render(<ShortcutListener keys={['Mod', 'K']} onTrigger={() => {}} description="Search" group="General" />)
    expect(globalShortcutRegistry.getSnapshot()).toEqual([
      { id: 'k+mod', keys: ['Mod', 'K'], description: 'Search', group: 'General' },
    ])
  })

  it('stays listed once while its keys are written anew on every render', async () => {
    const changed = vi.fn()
    await render(<ShortcutListener keys={['Mod', 'K']} onTrigger={() => {}} description="Search" />)
    const stop = globalShortcutRegistry.subscribe(changed)
    await render(<ShortcutListener keys={['Mod', 'K']} onTrigger={() => {}} description="Search" />)
    expect(changed).not.toHaveBeenCalled()
    stop()
  })
})

describe('a modal dialog', () => {
  const press = () => document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true, cancelable: true }))
  const open = () => {
    const dialog = document.createElement('div')
    dialog.setAttribute('aria-modal', 'true')
    document.body.appendChild(dialog)
    return dialog
  }

  it('keeps the keys from the page behind it, not from what comes with it', async () => {
    const page = vi.fn()
    const inside = vi.fn()
    await render(<ShortcutListener keys={['Escape']} onTrigger={page} />)
    const dialog = open()
    press()
    expect(page).not.toHaveBeenCalled()
    await render(
      <>
        <ShortcutListener keys={['Escape']} onTrigger={page} />
        <ShortcutListener keys={['Escape']} onTrigger={inside} />
      </>,
    )
    press()
    expect([page.mock.calls.length, inside.mock.calls.length]).toEqual([0, 1])
    dialog.remove()
    press()
    expect([page.mock.calls.length, inside.mock.calls.length]).toEqual([1, 1])
  })
})
