import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'

const CODE = /(?<!\.d)\.(js|mjs|ts|tsx|astro)$/
const NOT_PUBLISHED = /(^|\/)(__tests__|__mocks__)\/|\.(stories|test|spec)\.\w+$/
/** A token contract documents which variable a part can be themed with; it is not styling. */
const CONTRACT_FALLBACK = /fallback:\s*("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')/g
const COMMENT = /\/\*[\s\S]*?\*\/|(^|\s)\/\/.*$/gm
/** `var(--x)` with nothing to fall back on, and the `hsl(` before it when there is one. */
const READ = /(hsl\(\s*)?var\(\s*(--[\w-]+)\s*\)/g
const ASSIGNED = /(--[\w-]+)["']?\s*:/g
/** Tailwind's own variables, which its utilities set. */
const INTERNAL = /^--tw-/

/** The code of a folder that is published, without its comments. */
export function codeIn(dir: string): string[] {
  if (!existsSync(dir)) return []
  return readdirSync(dir, { recursive: true, encoding: 'utf8' })
    .filter((file) => CODE.test(file) && !NOT_PUBLISHED.test(file.split('\\').join('/')))
    .map((file) => readFileSync(join(dir, file), 'utf8').replace(COMMENT, '$1').replace(CONTRACT_FALLBACK, 'fallback: ""'))
}

/**
 * The theme tokens a component's own code reads by name with nothing to fall back on, as
 * written: `hsl(var(--primary))` or `var(--page-max-width)`. Where the component is drawn,
 * each needs a value. A variable the code sets itself is not one of them, and neither is
 * what another component it draws reads: that one is listed under its own name.
 */
export function readsOf(dirs: string[]): string[] {
  const code = dirs.flatMap(codeIn)
  const assigned = new Set(code.flatMap((text) => [...text.matchAll(ASSIGNED)].map(([, name]) => name)))
  const reads = new Set<string>()
  for (const text of code) {
    for (const [, hsl, name] of text.matchAll(READ)) {
      if (assigned.has(name) || INTERNAL.test(name)) continue
      // With an opacity after it, `hsl(var(--x) / 0.5)`, the token is read the same way.
      reads.add(hsl ? `hsl(var(${name}))` : `var(${name})`)
    }
  }
  return [...reads].sort()
}
