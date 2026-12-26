// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { ContentProtection, type ContentProtectionProps } from '../src/content-protection.js'

// React expects this flag outside of a browser.
;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let host: HTMLDivElement
let root: Root

beforeEach(() => {
  host = document.createElement('div')
  document.body.appendChild(host)
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

const show = (props: ContentProtectionProps) =>
  act(() =>
    root.render(
      <ContentProtection overlay={<button>Subscribe</button>} {...props}>
        <input aria-label="Note" />
      </ContentProtection>,
    ),
  )
const note = () => host.querySelector<HTMLInputElement>('input')!
const offer = () => host.querySelector('button')

describe('ContentProtection, locked', () => {
  it('leaves its children as they are until it is told of a lock', () => {
    show({})
    expect(note().parentElement).toBe(host.firstElementChild)
    expect(offer()).toBeNull()
  })

  it('blurs the content, keeps everybody out of it and shows the overlay', () => {
    show({ isLocked: true })
    const content = note().parentElement!
    expect(content.getAttribute('aria-hidden')).toBe('true')
    expect(content.hasAttribute('inert')).toBe(true)
    expect(content.className).toContain('pointer-events-none')
    expect(offer()!.closest('[inert], [aria-hidden=true]')).toBeNull()
    expect(host.firstElementChild!.getAttribute('data-locked')).toBe('true')
    expect(host.innerHTML).toContain('--rfr-content-protection-scrim-bg')
  })

  it('unlocks without starting the content anew', () => {
    show({ isLocked: true })
    const field = note()
    field.value = 'half a sentence'
    show({ isLocked: false })
    expect(note()).toBe(field)
    expect(note().value).toBe('half a sentence')
    expect(field.closest('[inert], [aria-hidden=true]')).toBeNull()
    expect(offer()).toBeNull()
  })

  it('can leave the content readable, or in reach', () => {
    show({ isLocked: true, blurSigma: 0 })
    expect(note().parentElement!.hasAttribute('aria-hidden')).toBe(false)
    show({ isLocked: true, absorbPointersWhenLocked: false })
    expect(note().closest('[inert]')).toBeNull()
    expect(note().parentElement!.className).not.toContain('pointer-events-none')
  })

  it('draws no scrim where there is nothing to read on it', () => {
    show({ isLocked: true, overlay: undefined })
    expect(host.innerHTML).not.toContain('--rfr-content-protection-scrim-bg')
  })

  it('takes the opacity and the angle of its watermark', () => {
    show({ watermarkText: 'Draft', watermarkOpacity: 0.2, watermarkAngle: 30 })
    const layer = host.querySelector<HTMLElement>('div[aria-hidden=true]')!
    expect(layer.style.getPropertyValue('--rfr-content-protection-watermark-opacity')).toBe('0.2')
    expect(layer.innerHTML).toContain('rotate(30)')
  })
})
