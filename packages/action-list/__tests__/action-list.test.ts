import { describe, it, expect } from 'vitest'
import { createActionListItem, actionListItemVariants, actionListTokens } from '../src/index.js'
import * as exported from '../src/index.js'

describe('createActionListItem', () => {
  it('defaults to an enabled, default-density row', () => {
    const api = createActionListItem()
    expect(api.dataAttributes).toEqual({
      'data-slot': 'action-list-item',
      'data-density': 'default',
    })
    expect(api.ariaProps).toEqual({})
  })

  it('marks disabled rows and carries the density', () => {
    const api = createActionListItem({ disabled: true, density: 'compact' })
    expect(api.dataAttributes['data-disabled']).toBe('')
    expect(api.dataAttributes['data-density']).toBe('compact')
    expect(api.ariaProps['aria-disabled']).toBe(true)
  })
})

describe('actionListItemVariants', () => {
  it('pads by density', () => {
    expect(actionListItemVariants()).toContain('py-[var(--rfr-action-list-padding-y,0.75rem)]')
    expect(actionListItemVariants({ density: 'compact' })).toContain(
      'py-[var(--rfr-action-list-padding-y-compact,0.5rem)]',
    )
  })

  it('is high enough for a finger, and has no line under a link', () => {
    const classes = actionListItemVariants({ density: 'compact' }).split(' ')
    expect(classes).toContain('[@media(pointer:coarse)]:min-h-11')
    expect(classes).toContain('no-underline')
  })

  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      ...Object.values(exported).filter((value) => typeof value === 'string'),
      actionListItemVariants(),
      actionListItemVariants({ density: 'compact' }),
    ].join(' ')
    for (const { variable, fallback } of Object.values(actionListTokens.tokens)) {
      expect(classes).toContain(`var(${variable},${fallback})`)
    }
  })
})
