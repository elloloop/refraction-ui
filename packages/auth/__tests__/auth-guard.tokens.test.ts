import { describe, expect, it } from 'vitest'
import { authGuardMessageClass, authGuardSpinnerClass, authGuardTokens } from '../src/auth-guard.styles.js'

const classes = `${authGuardMessageClass} ${authGuardSpinnerClass}`

describe('authGuardTokens', () => {
  it.each(Object.entries(authGuardTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-auth-guard-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('stands still for those who asked for less motion', () => {
    expect(authGuardSpinnerClass).toContain('motion-reduce:animate-none')
  })
})
