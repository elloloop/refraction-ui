// @vitest-environment jsdom
import { describe, it, expect, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot } from 'react-dom/client'
import { renderToStaticMarkup } from 'react-dom/server'
import { RefractionComposer, type ComposerTrigger } from '../src/index.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const container = document.createElement('div')
document.body.appendChild(container)
let root: ReturnType<typeof createRoot> | undefined

afterEach(() => {
  act(() => root?.unmount())
  root = undefined
})

/** Well past the debounce of a list that answers later. */
const ASKED_MS = 500

describe('RefractionComposer words and height', () => {
  it('asks for a message where a host has no words of its own', () => {
    expect(renderToStaticMarkup(<RefractionComposer />)).toContain('placeholder="Message"')
  })

  it('leaves most of the screen free however long the text is', () => {
    expect(renderToStaticMarkup(<RefractionComposer />)).toContain('max-h-[40vh]')
  })

  it('says in its own words that the suggestions could not be had', async () => {
    const broken: ComposerTrigger = {
      id: 'mention',
      symbol: '@',
      resolve: () => Promise.reject(new Error('socket closed')),
    }
    root = createRoot(container)
    act(() => root!.render(<RefractionComposer triggers={[broken]} />))
    const field = container.querySelector('textarea')!
    const set = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')!.set!
    await act(async () => {
      set.call(field, '@')
      field.setSelectionRange(1, 1)
      field.dispatchEvent(new Event('input', { bubbles: true }))
      // Longer than the wait before a remote list is asked for.
      await new Promise((resolve) => setTimeout(resolve, ASKED_MS))
    })
    expect(container.textContent).toContain("Couldn't load suggestions")
    expect(container.textContent).not.toContain('socket closed')
  })
})
