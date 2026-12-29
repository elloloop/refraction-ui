/**
 * Shows one example of one component, for scripts/parity/compare.mjs. The Flutter app beside it is
 * packages/flutter/example/lib/parity.dart. Both answer to window.parityShow and window.parityMeasure.
 */
import * as React from 'react'
import { flushSync } from 'react-dom'
import { createRoot } from 'react-dom/client'
import '../../packages/react-meta/src/styles.css'
import './styles.css'
import { ToastProvider } from '@refraction-ui/react-toast'
import { measure } from './measure'

export type Examples = Record<string, () => React.ReactNode>

const modules = import.meta.glob<{ default: Examples }>('./examples/*.tsx', { eager: true })
const examples = new Map(
  Object.entries(modules).map(([file, module]) => [file.replace(/^.*\/|\.tsx$/g, ''), module.default]),
)

const root = createRoot(document.getElementById('root')!)
let shown = 0

function show(component: string, example: string, theme: 'light' | 'dark') {
  const Example = examples.get(component)?.[example]
  if (!Example) return false
  document.documentElement.className = theme
  flushSync(() =>
    root.render(
      <ToastProvider key={++shown}>
        <Example />
      </ToastProvider>,
    ),
  )
  return true
}

declare global {
  interface Window {
    parityShow: typeof show
    parityMeasure: () => string
  }
}
window.parityShow = show
window.parityMeasure = () => JSON.stringify(measure())
// A browser asks for a font only when it first draws a letter of it, which would be after the first
// picture: every face of the stylesheet is loaded before the page says that it is ready.
void Promise.all([...document.fonts].map((face) => face.load())).then(() => {
  document.documentElement.dataset.ready = 'true'
})
