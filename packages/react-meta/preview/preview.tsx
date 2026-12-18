/**
 * The page `refraction preview` opens: every component and every docs example in one script,
 * so a picture needs no bundler, no server and no network. Built by scripts/embed-cli.mjs.
 */
import * as React from 'react'
import { flushSync } from 'react-dom'
import { createRoot } from 'react-dom/client'
import type { Drawing } from '@refraction-ui/cli/embed'
import * as library from '../src/index.js'
import * as form from '../src/form.js'
import * as theme from '../src/theme.js'
import { examples } from 'virtual:examples'

type AnyComponent = React.ComponentType<Record<string, unknown>>

const components = { ...form, ...theme, ...library } as unknown as Record<string, AnyComponent>

function toElements(drawing: Drawing): React.ReactNode {
  if (drawing.kind === 'component') {
    // In a box of its own, so it is as wide as it would be in a page.
    return <div>{React.createElement(components[drawing.name], drawing.props, drawing.text)}</div>
  }
  return drawing.examples.map(({ title, component, props }, index) => (
    <section key={index} className="space-y-2">
      <h2 className="text-sm font-medium text-muted-foreground">{title}</h2>
      {React.createElement(examples[drawing.id][component], props)}
    </section>
  ))
}

export function draw(drawing: Drawing): void {
  const root = createRoot(document.getElementById('refraction-preview')!)
  flushSync(() => root.render(<library.ToastProvider>{toElements(drawing)}</library.ToastProvider>))
}
