import { describe, it, expect } from 'vitest'
import { createAuthShell } from '../src/auth-shell.js'

// ---------------------------------------------------------------------------
// Default config
// ---------------------------------------------------------------------------

describe('createAuthShell — default config', () => {
  it('returns resolved config with all defaults', () => {
    const api = createAuthShell()
    expect(api.config.maxWidth).toBe('sm')
    expect(api.config.position).toBe('center')
    expect(api.config.showBackground).toBe(true)
  })

  it('respects partial config overrides', () => {
    const api = createAuthShell({ maxWidth: 'md', position: 'left' })
    expect(api.config.maxWidth).toBe('md')
    expect(api.config.position).toBe('left')
    expect(api.config.showBackground).toBe(true) // default
  })
})

// ---------------------------------------------------------------------------
// Container classes
// ---------------------------------------------------------------------------

describe('createAuthShell — containerClasses', () => {
  it('centered layout has items-center and justify-center', () => {
    const api = createAuthShell()
    expect(api.containerClasses).toContain('items-center')
    expect(api.containerClasses).toContain('justify-center')
    expect(api.containerClasses).toContain('min-h-screen')
    expect(api.containerClasses).toContain('flex')
  })

  it('left layout starts its parts at the start, with room before them', () => {
    const api = createAuthShell({ position: 'left' })
    expect(api.containerClasses).toContain('items-start')
    expect(api.containerClasses).toContain('sm:ps-16')
    expect(api.containerClasses).not.toContain('items-center')
  })

  it('showBackground adds bg-muted', () => {
    const api = createAuthShell()
    expect(api.containerClasses).toContain('--rfr-app-shell-auth-bg')
  })

  it('showBackground=false omits bg-muted', () => {
    const api = createAuthShell({ showBackground: false })
    expect(api.containerClasses).not.toContain('--rfr-app-shell-auth-bg')
  })
})

// ---------------------------------------------------------------------------
// Card classes
// ---------------------------------------------------------------------------

describe('createAuthShell — cardClasses', () => {
  it('default sm card has max-w-sm', () => {
    const api = createAuthShell()
    expect(api.cardClasses).toContain('max-w-sm')
    expect(api.cardClasses).toContain('w-full')
    expect(api.cardClasses).toContain('rounded-[var(--rfr-app-shell-auth-card-radius')
    expect(api.cardClasses).toContain('border-[length:var(--rfr-app-shell-border-width')
    expect(api.cardClasses).toContain('bg-[var(--rfr-app-shell-auth-card-bg')
    expect(api.cardClasses).toContain('p-[var(--rfr-app-shell-auth-card-padding')
    expect(api.cardClasses).toContain('[box-shadow:var(--rfr-app-shell-auth-card-shadow')
  })

  it('xs card has max-w-xs', () => {
    const api = createAuthShell({ maxWidth: 'xs' })
    expect(api.cardClasses).toContain('max-w-xs')
    expect(api.cardClasses).not.toContain('max-w-sm')
  })

  it('md card has max-w-md', () => {
    const api = createAuthShell({ maxWidth: 'md' })
    expect(api.cardClasses).toContain('max-w-md')
    expect(api.cardClasses).not.toContain('max-w-sm')
  })
})

// ---------------------------------------------------------------------------
// ARIA props
// ---------------------------------------------------------------------------

describe('createAuthShell — ARIA', () => {
  it('ariaProps has main role', () => {
    const api = createAuthShell()
    expect(api.ariaProps.role).toBe('main')
  })

  it('ariaProps has Authentication label', () => {
    const api = createAuthShell()
    expect(api.ariaProps['aria-label']).toBe('Authentication')
  })
})

// ---------------------------------------------------------------------------
// Edge cases
// ---------------------------------------------------------------------------

describe('createAuthShell — edge cases', () => {
  it('works with no config', () => {
    const api = createAuthShell()
    expect(api.config).toBeDefined()
    expect(api.containerClasses).toBeTruthy()
    expect(api.cardClasses).toBeTruthy()
    expect(api.ariaProps).toBeDefined()
  })

  it('works with empty config object', () => {
    const api = createAuthShell({})
    expect(api.config.maxWidth).toBe('sm')
  })
})
