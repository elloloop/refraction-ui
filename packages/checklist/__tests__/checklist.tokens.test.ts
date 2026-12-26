import { describe, expect, it } from 'vitest'
import {
  checklistBoxVariants,
  checklistDescriptionClass,
  checklistItemVariants,
  checklistLabelVariants,
  checklistListClass,
  checklistProgressClass,
  checklistTokens,
} from '../src/checklist.styles.js'

const classes = [
  ...(['true', 'false'] as const).flatMap((checked) => [checklistItemVariants({ checked }), checklistBoxVariants({ checked }), checklistLabelVariants({ checked })]),
  checklistListClass,
  checklistDescriptionClass,
  checklistProgressClass,
].join(' ')

describe('checklistTokens', () => {
  it.each(Object.entries(checklistTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-checklist-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})

describe('checklistItemVariants', () => {
  it('has its focus ring inside the row, where no list cuts it off', () => {
    expect(checklistItemVariants()).toContain('focus-visible:[outline-offset:-2px]')
  })

  it('starts where text starts, in either direction', () => {
    expect(checklistItemVariants()).toMatch(/(^| )text-start( |$)/)
  })
})
