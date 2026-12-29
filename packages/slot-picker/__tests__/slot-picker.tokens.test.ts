import { describe, expect, it } from 'vitest'
import {
  slotPickerDayNumberClass,
  slotPickerDayRowClass,
  slotPickerDayVariants,
  slotPickerEmptyClass,
  slotPickerGridClass,
  slotPickerSectionLabelClass,
  slotPickerSlotVariants,
  slotPickerTimezoneClass,
  slotPickerTokens,
  slotPickerVariants,
  slotPickerWeekdayVariants,
} from '../src/index.js'

const both = ['true', 'false'] as const

const classes = [
  slotPickerVariants(),
  slotPickerDayRowClass,
  slotPickerDayNumberClass,
  slotPickerGridClass,
  slotPickerSectionLabelClass,
  slotPickerTimezoneClass,
  slotPickerEmptyClass,
  ...both.flatMap((selected) => [
    slotPickerDayVariants({ selected }),
    slotPickerWeekdayVariants({ selected }),
    ...both.map((disabled) => slotPickerSlotVariants({ selected, disabled })),
  ]),
].join(' ')

describe('slotPickerTokens', () => {
  it.each(Object.entries(slotPickerTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-slot-picker-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })

  it('reads nothing it does not declare', () => {
    const declared = new Set(Object.values(slotPickerTokens.tokens).map((token) => token.variable))
    const read = [...classes.matchAll(/var\((--rfr-[\w-]+)/g)].map(([, name]) => name)
    expect(read.filter((name) => !declared.has(name!))).toEqual([])
  })
})

describe('slotPickerSlotVariants', () => {
  it('gives a taken time no hover, chosen or not', () => {
    for (const selected of both) {
      expect(slotPickerSlotVariants({ selected, disabled: 'true' })).not.toContain('hover:')
      expect(slotPickerSlotVariants({ selected, disabled: 'false' })).toContain('hover:bg-')
    }
  })

  it('is high enough for a finger, whatever its height is', () => {
    expect(slotPickerSlotVariants()).toContain('[@media(pointer:coarse)]:min-h-[max(2.75rem,var(--rfr-slot-picker-slot-height,')
  })

  it('lets a long time wrap and grow its row', () => {
    const classes = slotPickerSlotVariants().split(' ')
    expect(classes).not.toContain('whitespace-nowrap')
    expect(classes.filter((name) => /^h-/.test(name))).toEqual([])
    expect(classes).toContain('text-center')
  })

  it('keeps its size when chosen', () => {
    for (const variants of [slotPickerDayVariants, slotPickerSlotVariants]) {
      expect(variants({ selected: 'true' })).toContain('border-transparent')
      expect(variants({ selected: 'true' })).toContain('border-[length:')
    }
  })
})
