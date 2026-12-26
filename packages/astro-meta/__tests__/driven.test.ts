import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { expect, it } from 'vitest'

const packages = resolve(import.meta.dirname, '../..')
const read = (dir: string, ending: string) =>
  readdirSync(dir)
    .filter((name) => name.endsWith(ending))
    .map((name) => readFileSync(resolve(dir, name), 'utf8'))

// An adapter is named in a call of `drive`, or first in a row of a list of them.
const checks = read(resolve(packages, 'astro-meta/browser_test'), '.spec.ts').join('\n')
const driven = new Set([...checks.matchAll(/(?:\bdrive\(|^\s*\[\s*)'([\w-]+)'/gm)].map(([, slug]) => slug))

it('drives every adapter that has a script in a browser', () => {
  const missing = readdirSync(packages)
    .filter((name) => name.startsWith('astro-') && name !== 'astro-meta' && existsSync(resolve(packages, name, 'src')))
    .filter((name) => read(resolve(packages, name, 'src'), '.astro').some((source) => source.includes('<script')))
    .filter((name) => !driven.has(name.slice('astro-'.length)) && !existsSync(resolve(packages, name, 'browser_test')))
  expect(missing, 'add a check of it to packages/astro-meta/browser_test').toEqual([])
})
