export interface ThemeVariables {
  light: Record<string, string>
  dark: Record<string, string>
}

const declared = (css: string) =>
  Object.fromEntries(Array.from(css.matchAll(/(--[\w-]+)\s*:\s*([^;{}]+)/g), ([, name, value]) => [name, value.trim()]))

/** Reads the custom properties of a pasted theme: those of a block for `.dark` apart from all others. */
export function readThemeCSS(css: string): ThemeVariables {
  let dark = ''
  const light = css
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/([^{};]*)\{([^{}]*)\}/g, (block, selector: string, body: string) => {
      if (!/\bdark\b/.test(selector)) return block
      dark += `${body};`
      return ''
    })
  return { light: declared(light), dark: declared(dark) }
}

const block = (selector: string, variables: Record<string, string>) => {
  const lines = Object.entries(variables).map(([name, value]) => `  ${name}: ${value};`)
  return lines.length ? `${selector} {\n${lines.join('\n')}\n}\n` : ''
}

/** Stronger than the defaults in globals.css, whichever of the two loads last. */
export const writeThemeCSS = ({ light, dark }: ThemeVariables) =>
  block(':root:root', light) + block(':root.dark', dark)
