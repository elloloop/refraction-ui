import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import accepted from '../catalog/accepted-differences.json'
import { partName } from '../catalog/counterparts.js'
import { loadCatalog, type Loaded } from '../catalog/load.js'
import { findComponent, findGuide, searchCatalog, searchGuides } from '../catalog/search.js'
import { mainPart, type AcceptedDifference } from '../catalog/sync.js'
import type { Catalog, Component, Guide, Part, Prop, TypeShape } from '../catalog/types.js'
import { columns, count, firstSentence, indent, oneLine } from '../text.js'

const DEFAULT_LIMIT = 10
const DEFAULT_GUIDES = 3
const SUGGESTIONS = 3

export function withNote({ note }: Loaded, text: string): string {
  return note ? `note: ${note}\n\n${text}` : text
}

function summaryOf({ id, title, category, summary, parts }: Component) {
  return { id, title, category, summary, parts: parts.map((part) => part.name) }
}

export function guideSummaryOf({ id, title, kind, summary }: Guide) {
  return { id, title, kind, summary }
}

/** `refraction list` */
export function list(context: Context, options: { category?: string }): Result {
  const loaded = loadCatalog(context)
  const { components, package: name, version } = loaded.catalog
  const wanted = options.category?.toLowerCase()
  const shown = components.filter((component) => !wanted || component.category.toLowerCase() === wanted)
  const categories = [...new Set(components.map((component) => component.category))].sort()
  if (!shown.length) throw new CliError(`There is no category called ${options.category}.`, `The categories are ${categories.join(', ')}.`)
  const groups = categories.map((category) => ({ category, members: shown.filter((component) => component.category === category) })).filter(({ members }) => members.length)
  const text = [
    `${name} ${version}: ${count(shown.length, 'component')}`,
    ...groups.map(({ category, members }) => `${category}\n${wanted ? columns(members.map(({ id, summary }) => [id, firstSentence(summary)]), '  ') : `  ${members.map(({ id }) => id).join(', ')}`}`),
    ...(wanted ? [] : ['`refraction list --category <name>` says what each is for. `refraction search <words>` finds one.']),
  ].join('\n\n')
  return { data: { package: name, version, note: loaded.note, components: shown.map(summaryOf) }, text: withNote(loaded, text) }
}

/** `refraction search <words…>` */
export function search(context: Context, words: string[], options: { limit?: number }): Result {
  const loaded = loadCatalog(context)
  const query = words.join(' ')
  const components = searchCatalog(loaded.catalog, query).slice(0, options.limit ?? DEFAULT_LIMIT).map(({ component }) => component)
  const guides = searchGuides(loaded.catalog.guides ?? [], query).slice(0, options.limit ?? DEFAULT_GUIDES)
  const data = { query, note: loaded.note, matches: components.map(summaryOf), guides: guides.map(guideSummaryOf) }
  if (!components.length && !guides.length) {
    return { data, text: withNote(loaded, `Nothing matches "${query}". \`refraction list\` shows every component, and \`refraction guide\` every guide.`), exitCode: 1 }
  }
  const text = [
    ...(components.length ? [columns(components.map(({ id, summary }) => [id, firstSentence(summary)])), `See one with \`refraction show ${components[0].id}\`.`] : []),
    ...(guides.length ? [`Guides\n${columns(guides.map(({ id, kind, summary }) => [id, kind, firstSentence(summary)]), '  ')}`, `Read one with \`refraction guide ${guides[0].id}\`.`] : []),
  ].join('\n\n')
  return { data, text: withNote(loaded, text) }
}

export function requireComponent(catalog: Catalog, name: string): Component {
  const component = findComponent(catalog, name)
  if (component) return component
  const guide = findGuide(catalog.guides ?? [], name)
  const close = searchCatalog(catalog, name).slice(0, SUGGESTIONS).map((match) => match.component.id)
  throw new CliError(
    `${catalog.package} ${catalog.version} has no component called ${name}.`,
    guide ? `It is a guide: \`refraction guide ${guide.id}\`.` : close.length ? `Did you mean ${close.join(', ')}?` : 'List every component with `refraction list`.',
  )
}

/** `refraction show <component…>` */
export function show(context: Context, names: string[]): Result {
  const loaded = loadCatalog(context)
  const components = names.map((name) => requireComponent(loaded.catalog, name))
  return {
    data: {
      package: loaded.catalog.package,
      version: loaded.catalog.version,
      note: loaded.note,
      components: components.map((component) => ({ ...component, counterpart: counterpart(loaded.catalog, component) })),
    },
    text: withNote(loaded, components.map((component) => describeComponent(loaded.catalog, component)).join('\n\n\n')),
  }
}

/** The same component in the package of the other framework, or why that has none. */
interface Counterpart {
  framework: 'react' | 'flutter'
  name?: string
  reason?: string
}

/** Nothing for Astro, which `scripts/sync-check.mjs` does not compare. */
function counterpart({ framework }: Catalog, component: Component): Counterpart | undefined {
  if (framework === 'astro') return undefined
  const main = mainPart(component)
  const other = framework === 'flutter' ? 'react' : 'flutter'
  const only = (accepted as AcceptedDifference[]).find(({ component: id, option }) => id === component.id && (option === undefined || [option].flat().includes(main)))
  return only ? { framework: other, reason: only.reason } : { framework: other, name: partName(framework === 'flutter' ? 'flutter' : 'web', main) }
}

function describeCounterpart({ framework, name, reason }: Counterpart): string {
  const other = framework === 'flutter' ? 'Flutter' : 'React'
  return name ? `In ${other}: ${name}` : `Not in ${other}: ${reason}`
}

function describeSettings(id: string, settings: string[]): string {
  return `Style it with ${count(settings.length, 'custom property', 'custom properties')}, such as ${settings[0]}. \`refraction show ${id} --json\` lists them.`
}

function describeComponent(catalog: Catalog, component: Component): string {
  const { id, title, category, summary, parts, types, usage, examples, docsUrl, settings } = component
  const other = counterpart(catalog, component)
  const blocks = [
    `${title} (${category}, ${catalog.package} ${catalog.version})`,
    oneLine(summary),
    catalog.framework === 'flutter' ? dartImports(parts) : importLines(parts),
    ...parts.map(describePart),
    ...types.map(describeType),
    settings ? describeSettings(id, settings) : '',
  ]
  if (usage.length) blocks.push(`Example\n${indent(usage[0])}`)
  if (examples.length) {
    blocks.push(`Pictures: refraction preview ${id} --example <name>\n${columns(examples.map(({ id, title: name }) => [id, name]), '  ')}`)
  }
  if (other) blocks.push(describeCounterpart(other))
  if (docsUrl) blocks.push(docsUrl)
  return blocks.filter(Boolean).join('\n\n')
}

function importLines(parts: Part[]): string {
  const bySource = Map.groupBy(parts, (part) => part.from)
  return [...bySource].map(([from, members]) => `import { ${members.map((part) => part.name).join(', ')} } from '${from}'`).join('\n')
}

/** Dart imports a library whole. */
function dartImports(parts: Part[]): string {
  return [...new Set(parts.map((part) => part.from))].map((from) => `import '${from}';`).join('\n')
}

function describePart({ name, description, element, returns, props }: Part): string {
  const called = returns ? `${name}(…) gives ${returns}` : name
  const head = description ? `${called}: ${firstSentence(description)}` : called
  const inherited = element ? `Also takes every ${element} attribute.` : ''
  return [head, props.length ? describeProps(props) : '', inherited && indent(inherited)].filter(Boolean).join('\n')
}

function describeType({ name, members, definition }: TypeShape): string {
  return members ? `type ${name}\n${describeProps(members)}` : `type ${name} = ${definition}`
}

function describeProps(props: Prop[]): string {
  return props
    .map((prop) => {
      const value = `  ${prop.name}${prop.required ? '' : '?'}: ${prop.type}${prop.default === undefined ? '' : ` = ${prop.default}`}${prop.positional ? '  (given by place, without its name)' : ''}`
      return prop.description ? `${value}\n      ${oneLine(prop.description)}` : value
    })
    .join('\n')
}

/** The class most often written with a token: a foreground is a text colour, a border a border. */
function utility(name: string, color?: string): string {
  if (!color) return `var(${name})`
  if (color.endsWith('foreground')) return `text-${color}`
  return /^(border|input|ring)$/.test(color) ? `${color === 'ring' ? 'ring' : 'border'}-${color}` : `bg-${color}`
}

/** `refraction tokens [filter]` */
export function tokens(context: Context, filter?: string): Result {
  const loaded = loadCatalog(context)
  const shown = loaded.catalog.tokens.filter(({ name }) => !filter || name.toLowerCase().includes(filter.toLowerCase()))
  if (!shown.length) throw new CliError(`No token matches ${filter}.`, 'List every token with `refraction tokens`.')
  const data = { package: loaded.catalog.package, version: loaded.catalog.version, note: loaded.note, tokens: shown }
  if (!filter) {
    const colors = shown.filter((token) => token.color ?? token.use)
    const others = shown.filter((token) => !colors.includes(token))
    // Dart reads a colour from the theme by its name; a class of Tailwind's is made from it.
    const reader = colors[0]?.use?.replace(/\.[^.]+$/, '.<name>')
    const text = [
      `Colours\n  ${colors.map((token) => token.color ?? token.name).join(', ')}`,
      ...(others.length ? [`Others\n  ${others.map((token) => token.name).join(', ')}`] : []),
      `${reader ? `Read a colour as ${reader}.` : 'Use a colour as bg-<name>, text-<name> or border-<name>.'} \`refraction tokens <word>\` shows the values.`,
    ].join('\n\n')
    return { data, text: withNote(loaded, text) }
  }
  const rows = shown.map(({ name, light, dark, color, use }) => [name, light, dark ?? '(same)', use ?? utility(name, color)])
  return { data, text: withNote(loaded, columns([['token', 'light', 'dark', 'use it as'], ...rows])) }
}
