// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import { copyText } from '../src/index.js'

const clipboard = (writeText: (text: string) => Promise<void>) =>
  Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText } })

afterEach(() => {
  Reflect.deleteProperty(navigator, 'clipboard')
  Reflect.deleteProperty(document, 'execCommand')
  document.body.innerHTML = ''
})

describe('copyText', () => {
  it('writes to the clipboard', async () => {
    const write = vi.fn(async () => {})
    clipboard(write)
    expect(await copyText('one\ntwo')).toBe(true)
    expect(write).toHaveBeenCalledWith('one\ntwo')
  })

  it('copies from a field where the clipboard is refused, and gives the focus back', async () => {
    clipboard(() => Promise.reject(new Error('refused')))
    let copied: string | undefined
    document.execCommand = vi.fn(() => {
      copied = document.querySelector('textarea')?.value
      return true
    })
    const button = document.body.appendChild(document.createElement('button'))
    button.focus()
    expect(await copyText('one\ntwo')).toBe(true)
    expect(copied).toBe('one\ntwo')
    expect(document.querySelector('textarea')).toBeNull()
    expect(document.activeElement).toBe(button)
  })

  it('says so when nothing works', async () => {
    document.execCommand = () => {
      throw new Error('gone')
    }
    expect(await copyText('one')).toBe(false)
  })
})
