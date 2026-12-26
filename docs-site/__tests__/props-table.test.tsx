import { renderToStaticMarkup } from 'react-dom/server'
import { describe, expect, it } from 'vitest'
import { PropsTable } from '../src/components/props-table'

const render = (name: string) => renderToStaticMarkup(<PropsTable props={[{ name, type: 'string', description: 'What it is.' }]} />)

describe('PropsTable', () => {
  it('keeps a long name in one piece', () => {
    expect(render('showConversationList')).toContain('<span class="whitespace-nowrap">showConversationList</span>')
  })

  it('goes on to the next line between two names only', () => {
    expect(render('aria-label / aria-labelledby')).toContain(
      '<span class="whitespace-nowrap">aria-label</span> / <span class="whitespace-nowrap">aria-labelledby</span>',
    )
  })

  it('scrolls when it is wider than its place', () => {
    expect(render('open')).toMatch(/^<div class="[^"]*overflow-x-auto/)
  })
})
