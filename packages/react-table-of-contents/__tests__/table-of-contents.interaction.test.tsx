// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { TableOfContents } from '../src/table-of-contents.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

let root: Root | undefined

function render(element: React.ReactElement) {
  document.body.innerHTML = '<h2 id="intro">Introduction</h2><h3 id="setup">Setup</h3><div id="root"></div>'
  root = createRoot(document.getElementById('root')!)
  act(() => root!.render(element))
}

const marked = () => [...document.querySelectorAll('[aria-current=location]')].map((link) => link.textContent)
const listed = () => [...document.querySelectorAll('nav a')].map((link) => link.textContent)

afterEach(() => {
  act(() => root?.unmount())
  document.body.innerHTML = ''
})

// Nothing has a size here, so every heading counts as read and the last is marked.
describe('TableOfContents in a page', () => {
  it('lists the headings of the page and marks the one being read', () => {
    const onActiveIdChange = vi.fn()
    render(<TableOfContents onActiveIdChange={onActiveIdChange} />)
    expect(listed()).toEqual(['Introduction', 'Setup'])
    expect(marked()).toEqual(['Setup'])
    expect(onActiveIdChange).toHaveBeenCalledWith('setup')
  })

  it('takes the entries it is given instead, and still follows the page', () => {
    render(<TableOfContents items={[{ id: 'intro', text: 'Start here' }]} />)
    expect(listed()).toEqual(['Start here'])
    expect(marked()).toEqual(['Start here'])
  })

  it('marks the entry it is told, whatever is being read', () => {
    const onActiveIdChange = vi.fn()
    render(<TableOfContents activeId="intro" onActiveIdChange={onActiveIdChange} />)
    expect(marked()).toEqual(['Introduction'])
    expect(onActiveIdChange).toHaveBeenCalledWith('setup')
  })
})
