import type { Catalog } from '../catalog/types.js'
import { findPart } from '../catalog/search.js'
import { PUBLISHED } from '../project/packages.js'
import type { Element, Scan } from '../source/scan.js'

export type Severity = 'error' | 'warning'

export interface Finding {
  rule: RuleName
  severity: Severity
  line: number
  column: number
  message: string
  /** The component to use instead, when there is one. */
  use?: string
}

/** Every rule and what it is for. Errors are code that does not work; warnings are drift. */
export const RULES = {
  'unknown-export': { severity: 'error', about: 'Imports a name the installed version does not export.' },
  'private-package': { severity: 'error', about: 'Imports a Refraction package that is not published, or a file inside one.' },
  'raw-control': { severity: 'warning', about: 'Uses a plain HTML control or Material widget where Refraction has a component.' },
  'shadowed-component': { severity: 'warning', about: 'Exports a component under a name Refraction already uses for one.' },
  'raw-color': { severity: 'warning', about: 'Uses a fixed colour, which ignores the theme and dark mode.' },
} as const satisfies Record<string, { severity: Severity; about: string }>

export type RuleName = keyof typeof RULES

export type RawFinding = Omit<Finding, 'severity'>

/** Checks one file against the catalogue of the version it runs with. */
export function checkFile(scan: Scan, catalog: Catalog): Finding[] {
  return [...checkImports(scan, catalog), ...checkControls(scan, catalog), ...checkComponents(scan, catalog), ...checkColors(scan)]
    .filter(({ rule, line }) => !scan.ignoredInFile.has(rule) && !scan.ignoredOnLine.get(line)?.has(rule))
    .map((finding) => ({ ...finding, severity: RULES[finding.rule].severity }))
    .sort((a, b) => a.line - b.line || a.column - b.column)
}

const SCOPE = '@refraction-ui/'

function checkImports(scan: Scan, catalog: Catalog): RawFinding[] {
  return scan.imports.flatMap((imported): RawFinding[] => {
    const { source, name, line } = imported
    if (!source.startsWith(SCOPE)) return []
    const published = source.split('/').slice(0, 2).join('/')
    if (!PUBLISHED.includes(published)) {
      const place = catalog.exports[name]?.[0]
      const advice = place ? `Import ${name} from '${place}'.` : `Import from '${catalog.package}'.`
      return [{ rule: 'private-package', line, column: 1, message: `'${published}' is not published to npm. ${advice}` }]
    }
    if (published !== catalog.package || name === '*' || name === 'default' || source.endsWith('.css')) return []
    const places = catalog.exports[name] ?? catalog.typeExports[name]
    if (places?.includes(source)) return []
    const close = places ? undefined : closestName(name, catalog)
    const advice = places ? `Import it from '${places[0]}'.` : close ? `Did you mean ${close}?` : 'Look for another with `refraction search`.'
    return [{ rule: 'unknown-export', line, column: 1, message: `'${source}' ${catalog.version} does not export ${name}. ${advice}` }]
  })
}

const TYPO_DISTANCE = 2

export function closestName(name: string, catalog: Catalog): string | undefined {
  const names = [...Object.keys(catalog.exports), ...Object.keys(catalog.typeExports)]
  const ranked = names.map((candidate) => ({ candidate, distance: editDistance(name, candidate) })).sort((a, b) => a.distance - b.distance)
  return ranked[0]?.distance <= TYPO_DISTANCE ? ranked[0].candidate : undefined
}

/** How many letters have to be added, removed or changed to turn one word into another. */
function editDistance(a: string, b: string): number {
  if (Math.abs(a.length - b.length) > TYPO_DISTANCE) return Infinity
  let row = Array.from({ length: b.length + 1 }, (_, index) => index)
  for (let i = 1; i <= a.length; i++) {
    const next = [i]
    for (let j = 1; j <= b.length; j++) next[j] = Math.min(row[j] + 1, next[j - 1] + 1, row[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1))
    row = next
  }
  return row[b.length]
}

/** The components to use for an HTML control, best first. */
const CONTROLS: Record<string, string[]> = {
  button: ['Button', 'IconButton'],
  select: ['Select', 'NativeSelect'],
  textarea: ['Textarea'],
  dialog: ['Dialog', 'Sheet'],
  table: ['DataTable', 'Table'],
  progress: ['ProgressBar', 'RadialGauge'],
}
const INPUTS: Record<string, string[]> = {
  checkbox: ['Checkbox', 'Switch'],
  radio: ['RadioGroup', 'SegmentedControl'],
  range: ['Slider'],
  date: ['DatePicker'],
  time: ['TimePicker'],
  file: ['FileUpload'],
  password: ['PasswordInput', 'Input'],
  search: ['SearchBar', 'Input'],
  submit: ['Button'],
  reset: ['Button'],
  button: ['Button'],
}
const TEXT_INPUT = ['Input']
/** Never seen by the person using the page, so there is nothing to replace. */
const HIDDEN_INPUT = 'hidden'

function replacementsFor({ name, attributes }: Element): string[] {
  if (name !== 'input') return CONTROLS[name] ?? []
  const type = attributes.get('type') ?? 'text'
  return type === HIDDEN_INPUT ? [] : (INPUTS[type] ?? TEXT_INPUT)
}

function checkControls(scan: Scan, catalog: Catalog): RawFinding[] {
  return scan.elements.flatMap((element): RawFinding[] => {
    const available = replacementsFor(element).filter((name) => findPart(catalog, name))
    if (!available.length) return []
    const type = element.name === 'input' ? element.attributes.get('type') : undefined
    const tag = type ? `<input type="${type}">` : `<${element.name}>`
    return [{ rule: 'raw-control', line: element.line, column: element.column, message: `${tag} is a plain HTML control. Use ${available.join(' or ')}.`, use: available[0] }]
  })
}

function checkComponents(scan: Scan, catalog: Catalog): RawFinding[] {
  // A file that imports the library's version under another name is wrapping it, which is fine.
  const wrapped = new Set(scan.imports.filter(({ source }) => source.startsWith(SCOPE)).map(({ name }) => name))
  // A helper that stays inside its file cannot be imported in place of the library's.
  return scan.components.flatMap(({ name, line, column, exported }): RawFinding[] => {
    const found = !exported || wrapped.has(name) ? undefined : findPart(catalog, name)
    if (!found) return []
    const message = `${name} has the same name as Refraction's. Use that one, or rename this if it does something else.`
    return [{ rule: 'shadowed-component', line, column, message, use: name }]
  })
}

const SCALES = 'slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose'
const PROPERTIES = 'bg|text|border(?:-[trblxyse])?|ring|ring-offset|fill|stroke|from|via|to|outline|divide|shadow|accent|caret|decoration|placeholder'
const PALETTE_CLASS = new RegExp(`(?:^|[\\s:!])((?:${PROPERTIES})-(?:(?:${SCALES})-(?:50|[1-9]00|950)|black|white)(?:\\/[\\w.[\\]%]+)?)(?=$|\\s)`)
const COLOR_VALUE = '#(?:[0-9a-fA-F]{3,4}){1,2}|(?:rgb|hsl|oklch)a?\\([^)v]*\\)'
const ARBITRARY_CLASS = new RegExp(`(?:^|[\\s:!])((?:${PROPERTIES})-\\[(?:${COLOR_VALUE})\\])`)
const STYLE_VALUE = new RegExp(`(?:^|[\\s(,:])(${COLOR_VALUE})(?=$|[\\s),;])`)

function checkColors(scan: Scan): RawFinding[] {
  return scan.literals.flatMap(({ text, line, column, inStyle }): RawFinding[] => {
    const found = PALETTE_CLASS.exec(text) ?? ARBITRARY_CLASS.exec(text) ?? (inStyle ? STYLE_VALUE.exec(text) : null)
    if (!found) return []
    return [{ rule: 'raw-color', line, column, message: `${found[1]} is a fixed colour. Use a token, listed by \`refraction tokens\`.` }]
  })
}
