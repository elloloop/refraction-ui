import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import {
  Steps,
  Step,
  StepIndicator,
  StepContent,
  StepTitle,
  StepDescription,
  StepTrigger,
} from '../src/steps.js'

describe('Steps (React SSR)', () => {
  it('renders a div with the steps data-slot', () => {
    const html = renderToString(React.createElement(Steps, {}))
    expect(html).toContain('<div')
    expect(html).toContain('data-slot="steps"')
  })

  it('defaults to vertical orientation', () => {
    const html = renderToString(React.createElement(Steps, {}))
    expect(html).toContain('flex-col')
  })

  it('applies horizontal orientation classes', () => {
    const html = renderToString(React.createElement(Steps, { orientation: 'horizontal' }))
    expect(html).toContain('flex-row')
  })

  it('renders children and passes through HTML attributes', () => {
    const html = renderToString(
      React.createElement(Steps, { 'aria-label': 'Onboarding steps' }, 'step list'),
    )
    expect(html).toContain('aria-label="Onboarding steps"')
    expect(html).toContain('step list')
  })

  it('appends a custom className without dropping variant classes', () => {
    const html = renderToString(React.createElement(Steps, { className: 'my-steps' }))
    expect(html).toContain('my-steps')
    expect(html).toContain('flex-col')
  })
})

describe('Step (React SSR)', () => {
  it('renders a div with the step data-slot', () => {
    const html = renderToString(React.createElement(Step, {}))
    expect(html).toContain('data-slot="step"')
  })

  it('defaults to the upcoming (muted) status', () => {
    const html = renderToString(React.createElement(Step, {}))
    expect(html).toContain('text-[color:var(--rfr-steps-fg,hsl(var(--muted-foreground)))]')
  })

  it('applies the active status classes', () => {
    const html = renderToString(React.createElement(Step, { status: 'active' }))
    expect(html).toContain('text-[color:var(--rfr-steps-fg-active,hsl(var(--foreground)))]')
    expect(html).toContain('aria-current="step"')
    expect(html).toContain('data-state="active"')
  })

  it('applies the completed status classes', () => {
    const html = renderToString(React.createElement(Step, { status: 'completed' }))
    expect(html).toContain('text-[color:var(--rfr-steps-fg-completed,hsl(var(--foreground)))]')
    expect(html).not.toContain('aria-current')
  })
})

describe('StepIndicator (React SSR)', () => {
  it('renders a div with the step-indicator data-slot', () => {
    const html = renderToString(React.createElement(StepIndicator, {}))
    expect(html).toContain('data-slot="step-indicator"')
    expect(html).toContain('rounded-[var(--rfr-steps-indicator-radius,var(--radius-pill,9999px))]')
  })

  it('defaults to the upcoming status ring', () => {
    const html = renderToString(React.createElement(StepIndicator, {}))
    expect(html).toContain('border-[color:var(--rfr-steps-indicator-border,hsl(var(--input)))]')
  })

  it('renders the completed status as a filled primary disc', () => {
    const html = renderToString(React.createElement(StepIndicator, { status: 'completed' }))
    expect(html).toContain('border-[color:var(--rfr-steps-indicator-border-completed,hsl(var(--primary)))]')
    expect(html).toContain('bg-[var(--rfr-steps-indicator-bg-completed,hsl(var(--primary)))]')
  })

  it('renders the active status as a primary outline', () => {
    const html = renderToString(React.createElement(StepIndicator, { status: 'active' }))
    expect(html).toContain('border-[color:var(--rfr-steps-indicator-border-active,hsl(var(--primary)))]')
    expect(html).toContain('bg-[var(--rfr-steps-indicator-bg-active,transparent)]')
    expect(html).toContain('text-[color:var(--rfr-steps-indicator-fg-active,hsl(var(--primary-text,var(--primary))))]')
  })
})

describe('StepContent / StepTitle / StepDescription (React SSR)', () => {
  it('StepContent renders a div with the step-content data-slot', () => {
    const html = renderToString(React.createElement(StepContent, {}, 'content'))
    expect(html).toContain('data-slot="step-content"')
    expect(html).toContain('content')
  })

  it('StepTitle renders an h4 heading with the step-title data-slot', () => {
    const html = renderToString(React.createElement(StepTitle, {}, 'Account'))
    expect(html).toContain('<h4')
    expect(html).toContain('data-slot="step-title"')
    expect(html).toContain('Account')
  })

  it('StepTitle takes the level that fits the page', () => {
    expect(renderToString(<StepTitle as="h2">Account</StepTitle>)).toMatch(/^<h2 .*<\/h2>$/)
    expect(renderToString(<StepTitle as="div">Account</StepTitle>)).toMatch(/^<div .*<\/div>$/)
  })

  it('StepTrigger is a button that submits no form', () => {
    const html = renderToString(<StepTrigger disabled>Account</StepTrigger>)
    expect(html).toMatch(/^<button type="button"/)
    expect(html).toContain('data-slot="step-trigger"')
    expect(html).toContain('disabled=""')
  })

  it('StepDescription renders a paragraph with the step-description data-slot', () => {
    const html = renderToString(React.createElement(StepDescription, {}, 'Tell us about you'))
    expect(html).toContain('<p')
    expect(html).toContain('data-slot="step-description"')
    expect(html).toContain('Tell us about you')
  })

  it('composes a full step without crashing', () => {
    const html = renderToString(
      React.createElement(
        Steps,
        {},
        React.createElement(
          Step,
          { status: 'active' },
          React.createElement(StepIndicator, { status: 'active' }, '1'),
          React.createElement(
            StepContent,
            {},
            React.createElement(StepTitle, {}, 'Account'),
            React.createElement(StepDescription, {}, 'Create your account'),
          ),
        ),
      ),
    )
    expect(html).toContain('data-slot="steps"')
    expect(html).toContain('data-slot="step"')
    expect(html).toContain('data-slot="step-indicator"')
    expect(html).toContain('data-slot="step-content"')
    expect(html).toContain('data-slot="step-title"')
    expect(html).toContain('data-slot="step-description"')
  })
})
