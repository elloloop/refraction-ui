import type { Token } from '../catalog/types.js'

const RULE = /([^{}]+)\{([^{}]*)\}/g
const DECLARATION = /(--[\w-]+)\s*:\s*([^;]+);/g

export interface ColorScale {
  [name: string]: string | ColorScale
}

/** `{ primary: { DEFAULT: 'hsl(var(--primary))' } }` gives `--primary` → `primary`. */
function utilityNames(colors: ColorScale, path: string[] = []): Map<string, string> {
  const names = new Map<string, string>()
  for (const [key, value] of Object.entries(colors)) {
    const here = key === 'DEFAULT' ? path : [...path, key]
    if (typeof value === 'string') {
      const token = /var\((--[\w-]+)/.exec(value)?.[1]
      if (token) names.set(token, here.join('-'))
    } else {
      for (const [token, name] of utilityNames(value, here)) names.set(token, name)
    }
  }
  return names
}

/** Reads the default theme stylesheet: `:root` holds the light values, `.dark` the dark ones. */
export function readTokens(css: string, colors: ColorScale): Token[] {
  const utilities = utilityNames(colors)
  const tokens = new Map<string, Token>()
  for (const [, selector, body] of css.replace(/\/\*[\s\S]*?\*\//g, '').matchAll(RULE)) {
    const dark = selector.includes('.dark')
    if (!dark && !selector.includes(':root')) continue
    for (const [, name, raw] of body.matchAll(DECLARATION)) {
      const value = raw.trim().replace(/\s+/g, ' ')
      const token = tokens.get(name)
      const color = utilities.get(name)
      if (!token) tokens.set(name, { name, light: dark ? '' : value, ...(dark ? { dark: value } : {}), ...(color ? { color } : {}) })
      else if (dark && token.light !== value) token.dark = value
    }
  }
  return [...tokens.values()]
}
