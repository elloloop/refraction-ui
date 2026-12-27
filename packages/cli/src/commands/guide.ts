import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { loadGuides, type LoadedGuides } from '../catalog/load.js'
import { closestName } from '../check/rules.js'
import { findComponent, findGuide, searchGuides } from '../catalog/search.js'
import type { CodeFramework, Guide, GuideCode, GuideKind } from '../catalog/types.js'
import { columns, count, firstSentence, oneLine } from '../text.js'
import { guideSummaryOf, withNote } from './catalog.js'

export interface GuideOptions {
  /** `false` leaves the code out. */
  code?: boolean
}

const SUGGESTIONS = 3
const KINDS: Record<GuideKind, string> = { layout: 'Layouts: one kind of screen, with its code', rule: 'Rules: how to arrange a product' }
/** The name of each language where Markdown marks a block of code. */
const LANGUAGE: Record<CodeFramework, string> = { react: 'tsx', flutter: 'dart' }

/** `refraction guide [id]` */
export function guide(context: Context, id: string | undefined, options: GuideOptions): Result {
  const loaded = loadGuides(context)
  return id === undefined ? listGuides(loaded) : showGuide(loaded, requireGuide(loaded, id), options)
}

function listGuides(loaded: LoadedGuides): Result {
  const { package: name, version } = loaded.catalog
  const groups = (Object.keys(KINDS) as GuideKind[]).map((kind) => ({ kind, members: loaded.guides.filter((found) => found.kind === kind) })).filter(({ members }) => members.length)
  const text = [
    `${name} ${version}: ${count(loaded.guides.length, 'guide')}`,
    ...groups.map(({ kind, members }) => `${KINDS[kind]}\n${columns(members.map(({ id, summary }) => [id, firstSentence(summary)]), '  ')}`),
    'Read one with `refraction guide <id>`. `--no-code` leaves out the code.',
  ].join('\n\n')
  return { data: { package: name, version, note: loaded.note, guides: loaded.guides.map(guideSummaryOf) }, text: withNote(loaded, text) }
}

function requireGuide({ catalog, guides }: LoadedGuides, name: string): Guide {
  const found = findGuide(guides, name)
  if (found) return found
  const about = searchGuides(guides, name).slice(0, SUGGESTIONS).map(({ id }) => id)
  // The ids stand in for the names a package exports, which is what a typo is looked up in elsewhere.
  const typo = closestName(name.toLowerCase(), { ...catalog, exports: Object.fromEntries(guides.map(({ id }) => [id, []])), typeExports: {} })
  const close = about.length || !typo ? about : [typo]
  const component = findComponent(catalog, name)
  const hints = [
    component ? `It is a component: \`refraction show ${component.id}\`.` : '',
    close.length ? `Did you mean ${close.join(', ')}?` : component ? '' : `The guides are ${guides.map(({ id }) => id).join(', ')}.`,
  ]
  throw new CliError(`There is no guide called ${name}.`, hints.filter(Boolean).join(' '))
}

function showGuide(loaded: LoadedGuides, { code, ...rest }: Guide, options: GuideOptions): Result {
  const { package: name, version, framework, components } = loaded.catalog
  const shown = options.code === false ? undefined : code
  const has = (id: string) => components.some((component) => component.id === id)
  const missing = rest.components.filter((id) => !has(id))
  const blocks = [
    `${rest.title} (${rest.kind}, ${name} ${version})`,
    oneLine(rest.summary),
    [
      rest.components.some(has) ? `Components: ${rest.components.filter(has).join(', ')}. Read one with \`refraction show <component>\`.` : '',
      missing.length ? `Not in ${name}: ${missing.join(', ')}. Look for another with \`refraction search\`.` : '',
      rest.related.length ? `Other guides: ${rest.related.join(', ')}` : '',
    ]
      .filter(Boolean)
      .join('\n'),
    rest.text,
    shown ? describeCode(shown, name, shown.framework === framework) : '',
  ]
  return {
    data: { package: name, version, note: loaded.note, guide: { ...rest, ...(shown ? { code: shown } : {}) }, missing },
    text: withNote(loaded, blocks.filter(Boolean).join('\n\n')),
  }
}

function describeCode({ framework, text }: GuideCode, name: string, own: boolean): string {
  const about = own
    ? 'This is the whole screen. Copy it, and put your own data and words in place of the examples.'
    : `${name} has no code for this layout. This is the screen in React, to show the arrangement: keep its regions, order and sizes, and read each component with \`refraction show\`, because its props may differ here.`
  return `## Code\n\n${about}\n\n\`\`\`${LANGUAGE[framework]}\n${text}\n\`\`\``
}
