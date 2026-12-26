import { describe, it, expect } from 'vitest'
import {
  createSteps,
  createStep,
  createStepIndicator,
  createStepContent,
  createStepTitle,
  createStepDescription,
  createStepTrigger,
  stepContentVariants,
  stepDescriptionVariants,
  stepIndicatorVariants,
  stepTitleVariants,
  stepTriggerVariants,
  stepVariants,
  stepsTokens,
} from '../src/index.js'

describe('steps core — data-slot contract', () => {
  it('exposes the full steps slot family', () => {
    expect({
      steps: createSteps().dataAttributes['data-slot'],
      step: createStep().dataAttributes['data-slot'],
      indicator: createStepIndicator().dataAttributes['data-slot'],
      content: createStepContent().dataAttributes['data-slot'],
      title: createStepTitle().dataAttributes['data-slot'],
      description: createStepDescription().dataAttributes['data-slot'],
      trigger: createStepTrigger().dataAttributes['data-slot'],
    }).toEqual({
      steps: 'steps',
      step: 'step',
      indicator: 'step-indicator',
      content: 'step-content',
      title: 'step-title',
      description: 'step-description',
      trigger: 'step-trigger',
    })
  })

  it('says which way the steps run, and where each one stands', () => {
    expect(createSteps().dataAttributes['data-orientation']).toBe('vertical')
    expect(createSteps('horizontal').dataAttributes['data-orientation']).toBe('horizontal')
    expect(createStep().dataAttributes['data-state']).toBe('upcoming')
    expect(createStep('completed').dataAttributes['data-state']).toBe('completed')
    expect(createStepIndicator('active').dataAttributes['data-state']).toBe('active')
  })

  it('marks only the active step as the current one', () => {
    expect(createStep('active').dataAttributes['aria-current']).toBe('step')
    expect(createStep('completed').dataAttributes).not.toHaveProperty('aria-current')
    expect(createStep().dataAttributes).not.toHaveProperty('aria-current')
  })
})

describe('steps core — the look', () => {
  const statuses = ['completed', 'active', 'upcoming'] as const
  const everyClass = [
    ...statuses.flatMap((status) => [stepVariants({ status }), stepIndicatorVariants({ status })]),
    stepContentVariants(),
    stepTitleVariants(),
    stepTriggerVariants(),
    stepDescriptionVariants(),
  ].join(' ')

  it('reads every custom property it declares, with the fallback it declares', () => {
    for (const { variable, fallback } of Object.values(stepsTokens.tokens)) {
      expect(everyClass).toContain(`var(${variable},${fallback})`)
    }
  })

  it('colours the line after a completed step', () => {
    expect(stepVariants({ status: 'completed' })).toContain('before:bg-[var(--rfr-steps-connector-bg-completed')
    expect(stepVariants({ status: 'active' })).toContain('before:bg-[var(--rfr-steps-connector-bg,')
  })

  it('makes the whole step the button, and shows its focus around the indicator', () => {
    expect(stepTriggerVariants()).toContain('after:absolute after:inset-0')
    expect(stepIndicatorVariants()).toContain(':has([data-slot=step-trigger]:focus-visible)>&]:[outline:2px_solid')
    // Without an indicator the button is outlined itself.
    expect(stepTriggerVariants()).toContain('focus-visible:[outline:2px_solid')
  })

  it('draws no line after the last step', () => {
    expect(stepVariants()).toContain('last:before:hidden')
  })
})
