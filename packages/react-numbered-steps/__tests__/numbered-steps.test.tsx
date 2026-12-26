import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { NumberedSteps } from '../src/numbered-steps.js'
import type { NumberedStepItem } from '../src/numbered-steps.js'

const ITEMS_4: NumberedStepItem[] = [
  { title: 'Create an account', body: 'Sign up with your email address.' },
  { title: 'Configure settings', body: 'Choose your preferences.' },
  { title: 'Invite your team', body: 'Add teammates to your workspace.' },
  { title: 'Start building', body: 'Use the API to build your first feature.' },
]

const ITEMS_3: NumberedStepItem[] = [
  { title: 'Step one', body: 'First description.' },
  { title: 'Step two', body: 'Second description.' },
  { title: 'Step three', body: 'Third description.' },
]

const render = (props: React.ComponentProps<typeof NumberedSteps>) =>
  renderToString(React.createElement(NumberedSteps, props))

describe('NumberedSteps (SSR)', () => {
  it('renders the correct number of step cards', () => {
    const html = render({ items: ITEMS_4 })
    expect((html.match(/role="listitem"/g) ?? []).length).toBe(4)
  })

  it('renders role="list" on the container', () => {
    const html = render({ items: ITEMS_3 })
    expect(html).toContain('role="list"')
  })

  it('shows zero-padded ordinals for each step', () => {
    const html = render({ items: ITEMS_4 })
    expect(html).toContain('01')
    expect(html).toContain('02')
    expect(html).toContain('03')
    expect(html).toContain('04')
  })

  it('renders step titles', () => {
    const html = render({ items: ITEMS_3 })
    expect(html).toContain('Step one')
    expect(html).toContain('Step two')
    expect(html).toContain('Step three')
  })

  it('renders step bodies', () => {
    const html = render({ items: ITEMS_3 })
    expect(html).toContain('First description.')
    expect(html).toContain('Second description.')
    expect(html).toContain('Third description.')
  })

  it('takes elements as titles and bodies', () => {
    const html = renderToString(
      <NumberedSteps items={[{ title: <em>Connect</em>, body: <a href="/start">Start here</a> }]} />,
    )
    expect(html).toContain('<em>Connect</em>')
    expect(html).toContain('<a href="/start">Start here</a>')
  })

  it('has titles of the level the page needs, with the look they have as paragraphs', () => {
    const titles = (html: string, tag: string) => html.match(new RegExp(`<${tag} class="[^"]*">Step \\w+</${tag}>`, 'g'))
    const headings = titles(render({ items: ITEMS_3, as: 'h3' }), 'h3')
    expect(headings).toHaveLength(3)
    expect(titles(render({ items: ITEMS_3 }), 'p')).toEqual(headings!.map((heading) => heading.replaceAll('h3', 'p')))
  })

  it('applies explicit columns via inline style', () => {
    const html = render({ items: ITEMS_3, columns: 2 })
    expect(html).toContain('style="--numbered-steps-columns:2;')
  })

  it('takes as many columns as there are items, from two to five', () => {
    expect(render({ items: ITEMS_4 })).toContain('--numbered-steps-columns:4')
    expect(render({ items: ITEMS_3.slice(0, 1) })).toContain('--numbered-steps-columns:2')
  })

  it('goes from four columns to two, so that no step is left on its own', () => {
    expect(render({ items: ITEMS_4 })).toContain('--numbered-steps-fewer-columns:2')
  })

  it('keeps its columns beside a style of the caller', () => {
    const html = render({ items: ITEMS_3, style: { marginTop: 8 } })
    expect(html).toContain('--numbered-steps-columns:3')
    expect(html).toContain('margin-top:8px')
  })
})
