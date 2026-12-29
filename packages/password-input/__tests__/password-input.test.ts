import { describe, it, expect } from 'vitest'
import {
  createPasswordInput,
  DEFAULT_REVEAL_LABEL,
  DEFAULT_HIDE_LABEL,
} from '../src/password-input.js'
import { passwordInputTokens, passwordToggleVariants } from '../src/password-input.styles.js'

describe('createPasswordInput', () => {
  it('defaults to a masked password input', () => {
    const api = createPasswordInput()
    expect(api.inputType).toBe('password')
    expect(api.toggleLabel).toBe(DEFAULT_REVEAL_LABEL)
    expect(api.togglePressed).toBe(false)
  })

  it('reveals as text with the hide label when revealed', () => {
    const api = createPasswordInput({ revealed: true })
    expect(api.inputType).toBe('text')
    expect(api.toggleLabel).toBe(DEFAULT_HIDE_LABEL)
    expect(api.togglePressed).toBe(true)
  })

  it('uses custom reveal label when masked', () => {
    const api = createPasswordInput({ revealed: false, revealLabel: 'Reveal' })
    expect(api.toggleLabel).toBe('Reveal')
  })

  it('uses custom hide label when revealed', () => {
    const api = createPasswordInput({ revealed: true, hideLabel: 'Conceal' })
    expect(api.toggleLabel).toBe('Conceal')
  })
})

describe('passwordToggleVariants', () => {
  it('positions the toggle absolutely at the trailing edge', () => {
    const classes = passwordToggleVariants()
    expect(classes).toContain('absolute')
    expect(classes).toContain('end-[calc(var(--rfr-input-padding-x,0.75rem)+var(--rfr-input-border-width,max(1px,var(--border-width,1px)))-0.375rem)]')
  })

  it('is dimmed with a disabled input, and does not answer the pointer', () => {
    const classes = passwordToggleVariants()
    expect(classes).toContain('disabled:opacity-[var(--rfr-input-disabled-opacity,var(--disabled-opacity,0.5))]')
    expect(classes).toContain(' enabled:hover:text-')
  })

  it('appends a custom className', () => {
    const classes = passwordToggleVariants({ className: 'my-toggle' })
    expect(classes).toContain('my-toggle')
  })
})

describe('passwordInputTokens', () => {
  it.each(Object.entries(passwordInputTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(passwordToggleVariants()).toContain(`var(${token.variable},${token.fallback})`)
  })
})
