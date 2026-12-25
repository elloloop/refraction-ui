// @vitest-environment node
import { existsSync, readdirSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { createElement, isValidElement, type ComponentType, type ReactNode } from 'react'
import { renderToString } from 'react-dom/server'
import { describe, expect, it } from 'vitest'

const docs = resolve(__dirname, '../../../docs-site/src/app/components')
const examples = join(__dirname, 'examples')
const files = [
  ...readdirSync(docs).map((slug) => join(docs, slug, 'preview.tsx')),
  ...readdirSync(examples)
    .filter((name) => name.endsWith('.tsx'))
    .map((name) => join(examples, name)),
].filter((file) => existsSync(file))

/**
 * A server renders the page for many people, a browser once. An id from a
 * counter is another one every time, and React then keeps the server's name
 * for an element that the browser calls something else.
 */
describe('a React component renders the same page every time', () => {
  it.each(files.map((file) => [file.replace(`${docs}/`, '').replace(`${examples}/`, 'examples/'), file]))('%s', async (_name, file) => {
    const module: Record<string, unknown> = await import(file)
    for (const [name, example] of Object.entries(module)) {
      if (typeof example !== 'function' && !isValidElement(example)) continue
      const once = () => renderToString(isValidElement(example) ? (example as ReactNode) : createElement(example as ComponentType))
      const ids = (html: string) => html.match(/ (?:id|for|aria-[a-z]+|href|clip-path|fill)="[^"]*"/g) ?? []
      const first = once()
      expect(ids(once()), `${name} differs from one render to the next`).toEqual(ids(first))
    }
  })
})
