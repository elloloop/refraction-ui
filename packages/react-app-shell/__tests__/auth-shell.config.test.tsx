// @vitest-environment jsdom
import { afterEach, describe, expect, it } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot } from 'react-dom/client'
import { AuthShell } from '../src/auth-shell.js'
import { PageShell } from '../src/page-shell.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const host = document.createElement('div')
const root = createRoot(host)

afterEach(() => act(() => root.render(null)))

describe('a shell whose config changes', () => {
  it('draws the card at its new width', () => {
    const show = (maxWidth: 'xs' | 'md') =>
      act(() => root.render(<AuthShell config={{ maxWidth }}><AuthShell.Card>Form</AuthShell.Card></AuthShell>))
    show('xs')
    expect(host.querySelector('[data-auth-card]')!.className).toContain('max-w-xs')
    show('md')
    expect(host.querySelector('[data-auth-card]')!.className).toContain('max-w-md')
  })

  it('draws the page with its new bar height', () => {
    const show = (navHeight: string) => act(() => root.render(<PageShell config={{ navHeight }}>Page</PageShell>))
    show('3rem')
    show('5rem')
    expect(host.querySelector('[data-page-shell]')!.getAttribute('style')).toContain('5rem')
  })
})
