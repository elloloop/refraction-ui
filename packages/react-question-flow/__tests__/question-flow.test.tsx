import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { describe, expect, it } from 'vitest'
import { QuestionFlow, type QuestionFlowDefinition } from '../src/index.js'

const definition: QuestionFlowDefinition = {
  version: 1,
  id: 'd',
  welcome: { title: 'Hello there' },
  questions: [{ id: 'name', type: 'short-text', title: 'Your name?' }],
}

describe('QuestionFlow on the server', () => {
  it('writes the welcome', () => {
    expect(renderToString(<QuestionFlow definition={definition} />)).toContain('Hello there')
  })

  it('writes a question with a labelled field', () => {
    const html = renderToString(<QuestionFlow definition={definition} defaultCurrentId="name" />)
    expect(html).toContain('Your name?')
    expect(html).toMatch(/<label for="([^"]+)"/)
  })

  it('writes the whole page, and the states before the definition', () => {
    expect(renderToString(<QuestionFlow definition={definition} mode="page" />)).toContain('Submit')
    expect(renderToString(<QuestionFlow />)).toContain('Loading the questions')
    expect(renderToString(<QuestionFlow loadError onRetryLoad={() => {}} />)).toContain('Try again')
  })
})
