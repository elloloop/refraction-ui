import { existsSync, readFileSync, readdirSync, watch, writeFileSync } from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { parse } from 'yaml'

const site = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')

/** Where everything about the layouts is. The guides are the ones the command line prints. */
export const places = {
  guides: path.resolve(site, '../packages/cli/guides'),
  packages: path.resolve(site, '../packages'),
  layouts: path.join(site, 'src/app/layouts'),
  flutter: path.resolve(site, '../packages/flutter/example/lib/layouts'),
}

/** The sections of each kind of guide, in the order people read them. */
const sections = {
  layout: ['Use it when', 'Use something else when', 'Arrangement', 'Actions', 'States', 'Small screens', 'Mistakes'],
  rule: ['The rule', 'How to decide', 'Examples', 'Check'],
}

/** The states a screen can show, in the order they are offered. */
const states = ['ready', 'loading', 'empty', 'error', 'read-only']

const isText = (value) => typeof value === 'string' && value.trim() !== ''
const isList = (value) => Array.isArray(value) && value.every(isText)

const foldersIn = (folder) =>
  existsSync(folder)
    ? readdirSync(folder, { withFileTypes: true })
        .filter((entry) => entry.isDirectory())
        .map((entry) => entry.name)
        .sort()
    : []

/** A guide as it is written: its fields, and its text in Markdown. */
export function splitGuide(source) {
  const [, front, text] = /^---\n([\s\S]*?)\n---\n([\s\S]*)$/.exec(source.replace(/\r\n/g, '\n')) ?? []
  if (front === undefined) throw new Error('does not start with its fields between two lines of ---')
  return { fields: parse(front) ?? {}, text: text.trim() }
}

/** The states a screen says it can show, from the type of its `state` prop. */
export function statesOf(source) {
  const named = (name) => new RegExp(`\\btype\\s+${name}\\s*=([^;=]*?)(?=;|\\n\\s*\\n|\\n\\S)`).exec(source)?.[1] ?? ''
  const written = [...source.matchAll(/\bstate\?\s*:\s*((?:\|?\s*(?:'[\w-]+'|"[\w-]+"|[A-Z]\w*)\s*)+)/g)].map(([, type]) => {
    const text = type.replace(/\b[A-Z]\w*\b/g, named)
    return [...text.matchAll(/['"]([\w-]+)['"]/g)].map(([, value]) => value)
  })
  const own = written.find((values) => values.includes('ready'))
  if (!own) return ['ready']
  const unknown = own.filter((value) => !states.includes(value))
  if (unknown.length) throw new Error(`has a state ${unknown.join(', ')}, and a screen can be ${states.join(', ')}`)
  return states.filter((state) => own.includes(state))
}

function checkFields(id, fields, { ids, packages }) {
  const problems = [
    ...['id', 'title', 'summary'].filter((name) => !isText(fields[name])).map((name) => `has no ${name}`),
    ...['synonyms', 'components', 'related'].filter((name) => !isList(fields[name])).map((name) => `needs a list of ${name}`),
  ]
  if (!isText(fields.kind) || !Object.hasOwn(sections, fields.kind)) problems.push(`has the kind ${fields.kind}, and not layout or rule`)
  if (isText(fields.id) && fields.id !== id) problems.push(`has the id ${fields.id}, which is not the name of its folder`)
  if (isList(fields.related)) {
    for (const other of fields.related) if (other === id || !ids.includes(other)) problems.push(`is related to ${other}, which is not another guide`)
  }
  if (isList(fields.components)) {
    for (const component of fields.components) {
      if (!existsSync(path.join(packages, `react-${component}`))) problems.push(`names ${component}, which is not a component`)
    }
  }
  return problems
}

function checkSections(kind, text) {
  // A line in a block of code is no heading.
  const parts = text.replace(/^```[\s\S]*?^```/gm, '(code)').split(/^## +/m).slice(1)
  const headings = parts.map((part) => part.split('\n')[0].trim())
  const problems = parts
    .filter((part) => !part.split('\n').slice(1).join('').trim())
    .map((part) => `has nothing under ${part.split('\n')[0].trim()}`)
  if (headings.join('\n') !== sections[kind].join('\n')) {
    problems.push(`has the headings ${headings.join(', ') || '(none)'}, and a ${kind} has ${sections[kind].join(', ')}`)
  }
  return problems
}

/** families.json puts every guide in one place, and names no other. */
function checkFamilies({ families, rules }, kinds) {
  const listed = [
    ...families.flatMap((family) => family.layouts.map(({ id }) => ({ id, kind: 'layout' }))),
    ...rules.map((id) => ({ id, kind: 'rule' })),
  ]
  const ids = listed.map(({ id }) => id)
  return [
    ...listed.filter(({ id }) => !kinds.has(id)).map(({ id }) => `${id} is in families.json and has no guide`),
    ...listed.filter(({ id, kind }) => kinds.has(id) && kinds.get(id) !== kind).map(({ id, kind }) => `${id} is in families.json as a ${kind} and its guide is not one`),
    ...[...kinds.keys()].filter((id) => !ids.includes(id)).map((id) => `${id} has a guide and is not in families.json`),
    ...ids.filter((id, i) => ids.indexOf(id) !== i).map((id) => `${id} is in families.json twice`),
  ]
}

function readScreen(layouts, id) {
  const file = path.join(layouts, id, 'screen.tsx')
  if (!existsSync(file)) throw new Error(`has no screen: ${path.relative(site, file)}`)
  const source = readFileSync(file, 'utf8')
  if (!/^export default /m.test(source)) throw new Error('has a screen.tsx without a default export')
  return source
}

/** Reads every guide and what its screen can show. It throws when anything is missing or wrong. */
export function readGuides({ guides, packages, layouts, flutter } = places) {
  const ids = foldersIn(guides)
  const problems = []
  const kinds = new Map()
  const found = []
  for (const id of ids) {
    const report = (...list) => problems.push(...list.map((problem) => `${id} ${problem}`))
    const file = path.join(guides, id, 'guide.md')
    if (!existsSync(file)) {
      report('has no guide.md')
      continue
    }
    let guide
    try {
      guide = splitGuide(readFileSync(file, 'utf8'))
    } catch (error) {
      report(error.message)
      continue
    }
    const { title, kind, summary, synonyms, components, related } = guide.fields
    const entry = { id, title, kind, summary, synonyms, components, related }
    found.push(entry)
    report(...checkFields(id, guide.fields, { ids, packages }))
    if (!Object.hasOwn(sections, kind)) continue
    kinds.set(id, kind)
    report(...checkSections(kind, guide.text))
    if (kind !== 'layout') continue
    const inFlutter = `${id.replace(/-/g, '_')}.dart`
    if (!existsSync(path.join(flutter, inFlutter))) report(`has no screen for Flutter: ${inFlutter}`)
    try {
      entry.states = statesOf(readScreen(layouts, id))
    } catch (error) {
      report(error.message)
    }
  }
  for (const id of foldersIn(layouts)) {
    if (existsSync(path.join(layouts, id, 'screen.tsx')) && kinds.get(id) !== 'layout') problems.push(`${id} has a screen and no guide of a layout`)
  }
  problems.push(...checkFamilies(JSON.parse(readFileSync(path.join(layouts, 'families.json'), 'utf8')), kinds))
  if (problems.length) throw new Error(`The layouts are not complete:\n  ${problems.join('\n  ')}`)
  return found
}

const note = '// Written by scripts/guide-map.mjs. Do not edit.\n'

/**
 * Writes the list of the guides, and of the screens, each loaded on its own.
 * next.config.ts calls this, so that a new layout needs only its files and a
 * line in families.json, and a missing or wrong one stops the build.
 */
export function writeGuideMap(from = places) {
  const guides = readGuides(from)
  const screens = guides
    .filter(({ kind }) => kind === 'layout')
    .map(({ id }) => `  '${id}': () => import('./${id}/screen'),`)
  const files = {
    'guides.generated.ts': `${note}import type { Guide } from './guides'

export const written: Guide[] = ${JSON.stringify(guides, null, 2)}
`,
    'screens.generated.ts': `${note}import type { ComponentType } from 'react'

export const screens: Record<string, () => Promise<{ default: ComponentType<{ state?: any }> }>> = {
${screens.join('\n')}
}
`,
  }
  for (const [name, source] of Object.entries(files)) {
    const target = path.join(from.layouts, name)
    if (!existsSync(target) || readFileSync(target, 'utf8') !== source) writeFileSync(target, source)
  }
}

/** Keeps the lists right while the site runs in development. */
export function watchGuideMap(from = places) {
  let timer
  const changed = (_event, file) => {
    if (!file || !/(^|\/)(guide\.md|screen\.tsx)$|^families\.json$/.test(file)) return
    clearTimeout(timer)
    timer = setTimeout(() => {
      try {
        writeGuideMap(from)
      } catch (error) {
        console.error(error.message)
      }
    }, 200)
  }
  for (const folder of [from.guides, from.layouts]) watch(folder, { recursive: true }, changed).unref()
}

// By hand: node scripts/guide-map.mjs
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) writeGuideMap()
