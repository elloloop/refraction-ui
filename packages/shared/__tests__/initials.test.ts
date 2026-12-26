import { describe, expect, it } from 'vitest'
import { getInitials } from '../src/index.js'

describe('getInitials', () => {
  it('takes the first letters of the first and the last word', () => {
    expect(getInitials('Alice')).toBe('A')
    expect(getInitials('alice smith')).toBe('AS')
    expect(getInitials('Mary Jane Watson')).toBe('MW')
    expect(getInitials('  John   Doe  ')).toBe('JD')
  })

  it('keeps initials that are given as such', () => {
    expect(getInitials('JD')).toBe('JD')
    expect(getInitials('Al')).toBe('A')
  })

  it('takes whole characters, of any script', () => {
    expect(getInitials('李雷')).toBe('李')
    expect(getInitials('анна каренина')).toBe('АК')
    expect(getInitials('👩🏽‍🚀 Ada')).toBe('👩🏽‍🚀A')
    expect(getInitials('𝒜lice E\u0301douard')).toBe('𝒜E\u0301')
  })

  it('is empty without a name', () => {
    expect(getInitials('')).toBe('')
    expect(getInitials('   ')).toBe('')
  })
})
