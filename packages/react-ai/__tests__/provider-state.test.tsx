// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import type { TTSOptions } from '@refraction-ui/ai'
import { AIProvider, useAI, type AIContextValue } from '../src/ai-provider.js'
import { TTSProvider, useTTS, type TTSContextValue } from '../src/tts-provider.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

describe('AIProvider isGenerating', () => {
  it('stays on until the last of two requests has finished', async () => {
    const answers: Array<(text: string) => void> = []
    const slow = {
      name: 'slow',
      supportsVision: false,
      generateText: () => new Promise<string>((resolve) => answers.push(resolve)),
      generateJSON: async <T,>() => null as T,
    }
    let ai!: AIContextValue
    function Probe() {
      ai = useAI()
      return null
    }
    act(() =>
      root.render(
        <AIProvider providers={{ slow }}>
          <Probe />
        </AIProvider>,
      ),
    )
    let first!: Promise<string>
    act(() => {
      first = ai.generateText('a')
      void ai.generateText('b')
    })
    await act(async () => {
      answers[0]('done')
      await first
    })
    expect(ai.isGenerating).toBe(true)
  })
})

describe('TTSProvider isSpeaking', () => {
  it('ignores the end of a speech that another replaced', () => {
    const ends: Array<() => void> = []
    const voice = {
      name: 'voice',
      isSupported: true,
      speak: (_text: string, opts?: TTSOptions) => ends.push(opts!.onEnd!),
      stop: () => {},
    }
    let tts!: TTSContextValue
    function Probe() {
      tts = useTTS()
      return null
    }
    act(() =>
      root.render(
        <TTSProvider providers={{ voice }}>
          <Probe />
        </TTSProvider>,
      ),
    )
    act(() => tts.speak('a'))
    act(() => tts.speak('b'))
    act(() => ends[0]())
    expect(tts.isSpeaking).toBe(true)
    act(() => ends[1]())
    expect(tts.isSpeaking).toBe(false)
  })
})
