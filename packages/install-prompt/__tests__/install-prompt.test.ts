import { describe, it, expect } from 'vitest'
import { createInstallPrompt, type StorageAdapter } from '../src/install-prompt.js'
import {
  installPromptActionsClass,
  installPromptDismissClass,
  installPromptInstallClass,
  installPromptMessageClass,
  installPromptTokens,
  installPromptVariants,
} from '../src/install-prompt.styles.js'

function createMockStorage(initial: Record<string, string> = {}): StorageAdapter {
  const store = { ...initial }
  return {
    get(key) {
      return store[key] ?? null
    },
    set(key, value) {
      store[key] = value
    },
  }
}

describe('createInstallPrompt', () => {
  it('initializes with canShow=false and isDismissed=false', () => {
    const api = createInstallPrompt()
    expect(api.state.canShow).toBe(false)
    expect(api.state.isDismissed).toBe(false)
  })

  it('reads dismissed state from storage', () => {
    const storage = createMockStorage({ 'rfr-install-dismissed': 'true' })
    const api = createInstallPrompt({}, storage)
    expect(api.state.isDismissed).toBe(true)
  })

  it('uses custom storageKey', () => {
    const storage = createMockStorage({ 'my-key': 'true' })
    const api = createInstallPrompt({ storageKey: 'my-key' }, storage)
    expect(api.state.isDismissed).toBe(true)
  })

  it('show sets canShow to true when not dismissed', () => {
    const api = createInstallPrompt()
    api.show()
    expect(api.state.canShow).toBe(true)
  })

  it('show does not set canShow when dismissed', () => {
    const storage = createMockStorage({ 'rfr-install-dismissed': 'true' })
    const api = createInstallPrompt({}, storage)
    api.show()
    expect(api.state.canShow).toBe(false)
  })

  it('dismiss sets canShow=false and isDismissed=true', () => {
    const api = createInstallPrompt()
    api.show()
    api.dismiss()
    expect(api.state.canShow).toBe(false)
    expect(api.state.isDismissed).toBe(true)
  })

  it('dismiss persists to storage', () => {
    const storage = createMockStorage()
    const api = createInstallPrompt({}, storage)
    api.dismiss()
    expect(storage.get('rfr-install-dismissed')).toBe('true')
  })

  it('install calls prompt on the event object', () => {
    let called = false
    const api = createInstallPrompt()
    api.show()
    api.install({ prompt: () => { called = true } })
    expect(called).toBe(true)
    expect(api.state.canShow).toBe(false)
  })

  it('install handles missing prompt event', () => {
    const api = createInstallPrompt()
    api.show()
    api.install()
    expect(api.state.canShow).toBe(false)
  })

  it('provides correct ariaProps', () => {
    const api = createInstallPrompt()
    expect(api.ariaProps.role).toBe('region')
    expect(api.ariaProps['aria-label']).toBe('Install application')
  })
})

describe('installPromptVariants', () => {
  it('returns base banner styles', () => {
    const classes = installPromptVariants()
    expect(classes).toContain('fixed')
    expect(classes).toContain('bottom-0')
  })
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [installPromptVariants(), installPromptMessageClass].join(' ')
    for (const { variable, fallback } of Object.values(installPromptTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })

  it('stays away while it carries hidden, and keeps clear of a phone\'s home bar', () => {
    expect(installPromptVariants()).toContain('[&[hidden]]:hidden')
    expect(installPromptVariants()).toContain('env(safe-area-inset-bottom)')
  })

  it('puts the buttons below the message where there is no room beside it', () => {
    expect(installPromptVariants()).toContain('flex-wrap')
    expect(installPromptMessageClass).toContain('min-w-[6rem]')
    expect(installPromptActionsClass).toContain('flex-wrap')
  })

  it('draws its buttons from the button\'s own custom properties', () => {
    for (const classes of [installPromptInstallClass, installPromptDismissClass]) {
      expect(classes).toContain('rounded-[var(--rfr-button-radius,')
      expect(classes).toContain('h-[var(--rfr-button-height,')
      expect(classes).toContain('focus-visible:[outline:2px_solid_var(--rfr-button-ring,')
    }
    expect(installPromptInstallClass).toContain('bg-[var(--rfr-button-bg,hsl(var(--primary)))]')
    expect(installPromptDismissClass).toContain('bg-[var(--rfr-button-ghost-bg,transparent)]')
  })
})
