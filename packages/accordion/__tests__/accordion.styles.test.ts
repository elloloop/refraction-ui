import { describe, it, expect } from 'vitest'
import {
  accordionChevronClass,
  accordionContentClipClass,
  accordionContentTextClass,
  accordionContentVariants,
  accordionItemVariants,
  accordionTokens,
  accordionTriggerVariants,
  accordionVariants,
} from '../src/index.js'

describe('accordion look', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      accordionVariants(),
      accordionItemVariants(),
      accordionTriggerVariants(),
      accordionChevronClass,
      accordionContentVariants(),
      accordionContentClipClass,
      accordionContentTextClass,
    ].join(' ')
    for (const { variable, fallback } of Object.values(accordionTokens.tokens)) {
      // A class writes a space of the value as an underscore.
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })

  it('stops everything that moves where the reader asks for less motion', () => {
    for (const classes of [accordionTriggerVariants(), accordionChevronClass, accordionContentVariants()]) {
      expect(classes).toContain('motion-reduce:transition-none')
    }
  })
})
