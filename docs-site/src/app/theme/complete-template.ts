/**
 * What the prompt generator asks for and the config editor starts from. The names and values are those
 * of the default theme, so that a new token is asked for as soon as the library has it.
 *
 * SIMPLE_THEME_TEMPLATE: the colours that a brand changes, the fonts and the base radius.
 * ADVANCED_THEME_TEMPLATE: every value of a theme that a component reads.
 */
import { generateThemeCSS, refractionTheme } from '@refraction-ui/tailwind-config'
import { readThemeCSS } from '../../lib/theme-css'

/** Values of a theme that no component reads yet. */
export const UNREAD_VARIABLES = [
  '--button-style',
  '--container-max-width',
  '--focus-ring-style',
  '--glass-bg',
  '--hover-effect',
  '--icon-stroke-width',
  '--icon-style',
  '--input-style',
  '--link-style',
  '--scrollbar-style',
  '--selection-background',
  '--selection-foreground',
  '--spacing-scale',
  '--table-style',
  '--tooltip-style',
]

/** The colours of categories are the same in every theme. */
const isAsked = (name: string) => !UNREAD_VARIABLES.includes(name) && !name.startsWith('--category-')

/** The first group that a name fits is its own. */
const groups: { title: string; names: RegExp; simple?: boolean }[] = [
  { title: 'SHADOWS & OVERLAY', names: /shadow|^--overlay-opacity$/ },
  { title: 'SURFACES & TEXT', names: /^--(background|foreground|card|popover|muted|placeholder|surface|overlay)(-foreground|-subtle)?$/, simple: true },
  { title: 'BRAND', names: /^--(primary|secondary|accent|tertiary)(-|$)/, simple: true },
  { title: 'DANGER', names: /^--destructive(-|$)/, simple: true },
  { title: 'STATUS', names: /^--(success|warning|info|pending|neutral|positive|caution|done)(-|$)/ },
  { title: 'LINES', names: /^--(border|border-subtle|input|ring)$/, simple: true },
  { title: 'SIDEBAR', names: /^--sidebar-/, simple: true },
  { title: 'CHARTS', names: /^--chart-/ },
  { title: 'FONTS', names: /^--font-(sans|heading|mono)$/, simple: true },
  { title: 'TYPE', names: /^--(heading-|font-size-)/ },
  { title: 'SHAPE', names: /^--radius$/, simple: true },
  { title: 'SHAPE OF COMPONENTS', names: /-radius$/ },
  { title: 'SIZE & DETAIL', names: /./ },
]

const all = readThemeCSS(generateThemeCSS(refractionTheme))

function template(simple: boolean) {
  const write = (selector: string, values: Record<string, string>) => {
    const names = Object.keys(values).filter(isAsked)
    const sections = groups.flatMap((group) => {
      if (simple && !group.simple) return []
      const own = names.filter((name) => groups.find(({ names }) => names.test(name)) === group)
      return own.length ? [[`  /* ${group.title} */`, ...own.map((name) => `  ${name}: ${values[name]};`)].join('\n')] : []
    })
    return `${selector} {\n${sections.join('\n\n')}\n}`
  }
  // The shape is the same in the dark.
  const { '--radius': _, ...dark } = all.dark
  return `${write(':root', all.light)}\n\n${write('.dark', dark)}`
}

export const SIMPLE_THEME_TEMPLATE = template(true)
export const ADVANCED_THEME_TEMPLATE = template(false)

const countOf = (css: string) => Object.keys(readThemeCSS(css).light).length
export const SIMPLE_VARIABLE_COUNT = countOf(SIMPLE_THEME_TEMPLATE)
export const ADVANCED_VARIABLE_COUNT = countOf(ADVANCED_THEME_TEMPLATE)
