// @vitest-environment node
import { existsSync, readdirSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { createElement, isValidElement, type ComponentType, type ReactNode } from 'react'
import { renderToString } from 'react-dom/server'
import { touchTextClass } from '@refraction-ui/shared'
import { JSDOM } from 'jsdom'
import { describe, expect, it } from 'vitest'

const packages = resolve(__dirname, '../..')
const docs = resolve(packages, '../docs-site/src/app/components')
const examples = join(__dirname, 'examples')
const pages = [
  ...readdirSync(docs).map((slug) => join(docs, slug, 'preview.tsx')),
  ...readdirSync(examples)
    .filter((name) => name.endsWith('.tsx'))
    .map((name) => join(examples, name)),
].filter((file) => existsSync(file))
const styles = readdirSync(packages)
  .flatMap((name) => {
    const src = join(packages, name, 'src')
    return existsSync(src) ? readdirSync(src).map((file) => join(src, file)) : []
  })
  .filter((file) => /[./]styles\.ts$/.test(file))

/** What brings up the keyboard or the platform's list, and so makes a phone zoom. */
const textControl =
  'textarea, select, [contenteditable]:not([contenteditable=false]), input:not([type=hidden], [type=checkbox], [type=radio], [type=range], [type=file], [type=color], [type=button], [type=submit], [type=reset], [type=image])'

const has = (classes: string) => classes.split(/\s+/).includes(touchTextClass)

/** A bare control in a group has the size from the group. */
const fromParent = /(?:^|\s)\[@media\(pointer:coarse\)\]:\[:where\(&>:is\(input,select,textarea\)\)\]:text-\[length:max\(var\(--input-touch-font-size,16px\),/

/**
 * A class that is on a text control itself: only one has a placeholder or a
 * corner to resize it by. `[&_textarea]:placeholder:…` is on what is around it.
 */
const isOfControl = (classes: string) =>
  classes.split(/\s+/).some((name) => !name.includes('&') && /(?:^|:)(?:placeholder:text-|resize(?:-[xy]|-none)?$)/.test(name))

/** A phone's browser zooms the page into a field with text under 16px. One class, in every text control, is against that. */
describe('no text control makes a phone zoom', () => {
  it.each(pages.map((file) => [file.replace(`${docs}/`, '').replace(`${examples}/`, 'examples/'), file]))('%s', async (_name, file) => {
    const module: Record<string, unknown> = await import(file)
    for (const [name, example] of Object.entries(module)) {
      if (typeof example !== 'function' && !isValidElement(example)) continue
      const html = renderToString(isValidElement(example) ? (example as ReactNode) : createElement(example as ComponentType))
      const page = new JSDOM(html).window.document
      const small = [...page.querySelectorAll(textControl)]
        // One without a class is the example's own.
        .filter((el) => el.hasAttribute('class') && !el.closest('[aria-hidden=true], .sr-only'))
        .filter((el) => !has(el.className) && !fromParent.test(el.parentElement?.className ?? ''))
        .map((el) => (el.cloneNode() as Element).outerHTML.slice(0, 200))
      expect(small, `give these in "${name}" touchTextClass from @refraction-ui/shared`).toEqual([])
    }
  })

  it.each(styles.map((file) => [file.replace(`${packages}/`, ''), file]))('%s', async (_name, file) => {
    const small = Object.entries((await import(file)) as Record<string, unknown>).flatMap(([name, value]) => {
      const classes = typeof value === 'function' && name.endsWith('Variants') ? (value as () => unknown)() : value
      return typeof classes === 'string' && isOfControl(classes) && !has(classes) ? [name] : []
    })
    expect(small, 'give these touchTextClass from @refraction-ui/shared').toEqual([])
  })
})
