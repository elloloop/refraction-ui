// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { REACTION_LIFETIME_MS } from '@refraction-ui/floating-reactions'
import { useFloatingReactions, type UseFloatingReactionsResult } from '../src/floating-reactions.js'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

describe('useFloatingReactions', () => {
  let root: Root
  let api: UseFloatingReactionsResult

  function Probe() {
    api = useFloatingReactions()
    return null
  }

  beforeEach(() => {
    vi.useFakeTimers()
    root = createRoot(document.createElement('div'))
    act(() => root.render(<Probe />))
  })

  afterEach(() => {
    act(() => root.unmount())
    vi.useRealTimers()
  })

  const ids = () => api.reactions.map((reaction) => reaction.id)

  it('keeps the time of a reaction that arrives twice', () => {
    act(() => api.emit('👋', { id: 'a' }))
    act(() => void vi.advanceTimersByTime(REACTION_LIFETIME_MS - 1000))
    act(() => api.emit('👋', { id: 'a' }))
    expect(vi.getTimerCount()).toBe(1)
    act(() => void vi.advanceTimersByTime(1000))
    expect(ids()).toEqual([])
  })

  it('does not let an old timer take a reaction sent after a clear', () => {
    act(() => api.emit('👋', { id: 'a' }))
    act(() => void vi.advanceTimersByTime(REACTION_LIFETIME_MS - 1000))
    act(() => api.clear())
    act(() => api.emit('👋', { id: 'a' }))
    act(() => void vi.advanceTimersByTime(1000))
    expect(ids()).toEqual(['a'])
  })
})
