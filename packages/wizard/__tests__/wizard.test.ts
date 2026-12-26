import { describe, it, expect } from 'vitest'
import {
  createWizard,
  getStepState,
  getNextIndex,
  getPrevIndex,
  canAdvance,
  wizardProgress,
  showStep,
  wizardConnectorVariants,
  wizardContentClass,
  wizardFooterClass,
  wizardPrimaryButtonVariants,
  wizardRailVariants,
  wizardSecondaryButtonVariants,
  wizardStepIndicatorVariants,
  wizardStepItemVariants,
  wizardStepLabelVariants,
  wizardStepOptionalClass,
  wizardStepTextVariants,
  wizardTokens,
  wizardVariants,
  type WizardStep,
} from '../src/index.js'

const steps: WizardStep[] = [
  { id: 'goal', label: 'Goal' },
  { id: 'region', label: 'Region' },
  { id: 'expectations', label: 'Expectations' },
  { id: 'placement', label: 'Placement', optional: true },
  { id: 'account', label: 'Account' },
]

describe('getStepState', () => {
  it('marks steps before currentIndex as complete', () => {
    const states = getStepState(steps, 2)
    expect(states[0].status).toBe('complete')
    expect(states[1].status).toBe('complete')
  })

  it('marks the step at currentIndex as current', () => {
    const states = getStepState(steps, 2)
    expect(states[2].status).toBe('current')
  })

  it('marks steps after currentIndex as upcoming', () => {
    const states = getStepState(steps, 2)
    expect(states[3].status).toBe('upcoming')
    expect(states[4].status).toBe('upcoming')
  })

  it('passes through step and index fields', () => {
    const states = getStepState(steps, 0)
    expect(states[0].step).toBe(steps[0])
    expect(states[0].index).toBe(0)
    expect(states[4].index).toBe(4)
  })

  it('returns all upcoming when currentIndex is 0', () => {
    const states = getStepState(steps, 0)
    expect(states[0].status).toBe('current')
    expect(states.slice(1).every((s) => s.status === 'upcoming')).toBe(true)
  })

  it('returns all complete except last when at last step', () => {
    const last = steps.length - 1
    const states = getStepState(steps, last)
    expect(states[last].status).toBe('current')
    expect(states.slice(0, last).every((s) => s.status === 'complete')).toBe(true)
  })
})

describe('getNextIndex', () => {
  it('advances by 1', () => {
    expect(getNextIndex(1, 5)).toBe(2)
  })

  it('clamps at the last step', () => {
    expect(getNextIndex(4, 5)).toBe(4)
  })

  it('returns currentIndex for empty wizard', () => {
    expect(getNextIndex(0, 0)).toBe(0)
  })
})

describe('getPrevIndex', () => {
  it('moves back by 1', () => {
    expect(getPrevIndex(3)).toBe(2)
  })

  it('clamps at 0', () => {
    expect(getPrevIndex(0)).toBe(0)
  })
})

describe('canAdvance', () => {
  it('returns true when not on the last step', () => {
    expect(canAdvance(0, 5)).toBe(true)
    expect(canAdvance(3, 5)).toBe(true)
  })

  it('returns false when on the last step', () => {
    expect(canAdvance(4, 5)).toBe(false)
  })

  it('returns false for empty wizard', () => {
    expect(canAdvance(0, 0)).toBe(false)
  })
})

describe('wizardProgress', () => {
  it('returns 0 at the start', () => {
    expect(wizardProgress(0, 4)).toBe(0)
  })

  it('returns fractional progress mid-flow', () => {
    expect(wizardProgress(2, 4)).toBe(0.5)
    expect(wizardProgress(3, 4)).toBe(0.75)
  })

  it('returns 1 when currentIndex equals count (flow complete)', () => {
    expect(wizardProgress(4, 4)).toBe(1)
  })

  it('returns 0 for an empty wizard', () => {
    expect(wizardProgress(0, 0)).toBe(0)
  })
})

describe('createWizard', () => {
  it('sets role=group and data-step/orientation attributes', () => {
    const { ariaProps, dataAttributes } = createWizard({
      currentIndex: 2,
      count: 5,
      orientation: 'vertical',
    })
    expect(ariaProps.role).toBe('group')
    expect(dataAttributes['data-step']).toBe('2')
    expect(dataAttributes['data-orientation']).toBe('vertical')
    expect(dataAttributes['data-count']).toBe('5')
  })

  it('defaults to index 0 and vertical orientation', () => {
    const { dataAttributes } = createWizard()
    expect(dataAttributes['data-step']).toBe('0')
    expect(dataAttributes['data-orientation']).toBe('vertical')
  })

  it('omits data-count when count is 0 (unset)', () => {
    const { dataAttributes } = createWizard({ currentIndex: 0 })
    expect(dataAttributes['data-count']).toBeUndefined()
  })
})

describe('the look of a wizard', () => {
  const orientations = ['vertical', 'horizontal'] as const
  const statuses = ['complete', 'current', 'upcoming'] as const
  const everyClass = [
    ...orientations.flatMap((orientation) => [
      wizardVariants({ orientation }),
      wizardRailVariants({ orientation }),
      wizardStepItemVariants({ orientation }),
      wizardStepTextVariants({ orientation }),
      wizardConnectorVariants({ orientation, complete: 'true' }),
      wizardConnectorVariants({ orientation, complete: 'false' }),
    ]),
    ...statuses.flatMap((status) => [wizardStepIndicatorVariants({ status }), wizardStepLabelVariants({ status })]),
    wizardStepOptionalClass,
    wizardContentClass,
    wizardFooterClass,
  ].join(' ')

  it('reads every custom property it declares, with the fallback it declares', () => {
    for (const { variable, fallback } of Object.values(wizardTokens.tokens)) {
      expect(everyClass).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })

  it('colours the line after a complete step', () => {
    expect(wizardConnectorVariants({ complete: 'true' })).toContain('--rfr-wizard-connector-bg-complete')
    expect(wizardConnectorVariants({ complete: 'false' })).not.toContain('--rfr-wizard-connector-bg-complete')
  })

  it('gives its buttons the look a brand gives every button', () => {
    for (const classes of [wizardPrimaryButtonVariants(), wizardSecondaryButtonVariants()]) {
      expect(classes).toContain('rounded-[var(--rfr-button-radius,')
      expect(classes).toContain('h-[var(--rfr-button-height,')
      expect(classes).toContain('focus-visible:[outline:')
    }
  })
})

describe('showStep', () => {
  const box = (left: number, width: number) => ({ getBoundingClientRect: () => ({ left, width }) })
  const railOf = (scrollWidth: number) =>
    ({ ...box(0, 200), scrollWidth, clientWidth: 200, scrollLeft: 0, children: [box(0, 100), box(100, 100), box(200, 100)] }) as unknown as HTMLElement

  it('puts a step in the middle of a rail that scrolls', () => {
    const rail = railOf(300)
    showStep(rail, 2)
    expect(rail.scrollLeft).toBe(150)
  })

  it('leaves a rail alone that has room for its steps, and one without that step', () => {
    const wide = railOf(200)
    showStep(wide, 2)
    expect(wide.scrollLeft).toBe(0)
    const narrow = railOf(300)
    showStep(narrow, 7)
    expect(narrow.scrollLeft).toBe(0)
  })
})
