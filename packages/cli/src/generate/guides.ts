import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { parse as parseScript } from '@babel/parser'
import { parse } from 'yaml'
import type { CodeFramework, Framework, Guide, GuideCode, GuideKind } from '../catalog/types.js'
import { scanDart } from '../source/dart.js'

export interface GuideSources {
  /** Each guide is a `guide.md` in a folder here that is named after its id. */
  guidesDir: string
  /** The code of each layout is here, under the same id. */
  layoutsDir: string
}

export interface GuideOptions extends GuideSources {
  framework: Framework
  /** The ids of the components there are. Left out for a package that does not have every one a guide names. */
  components?: string[]
}

/** The sections of each kind, in the order people read them. */
const SECTIONS: Record<GuideKind, string[]> = {
  layout: ['Use it when', 'Use something else when', 'Arrangement', 'Actions', 'States', 'Small screens', 'Mistakes'],
  rule: ['The rule', 'How to decide', 'Examples', 'Check'],
}
const TEXTS = ['id', 'title', 'kind', 'summary']
const LISTS = ['synonyms', 'components', 'related']

const GUIDE_FILE = 'guide.md'
const GUIDE = /^---\n([\s\S]*?)\n---\n([\s\S]*)$/
/** A line inside one is no heading. */
const CODE_BLOCK = /^```[\s\S]*?^```/gm

const CODE_FRAMEWORK: Record<Framework, CodeFramework> = { react: 'react', astro: 'react', flutter: 'flutter' }
/** What an app that has the library can import, so the code works where it is copied to. */
const ALLOWED: Record<CodeFramework, RegExp> = {
  react: /^(react|@refraction-ui\/react)$/,
  flutter: /^(dart:\w+|package:flutter\/(widgets|material|services)\.dart|package:refraction_ui\/refraction_ui\.dart)$/,
}

type Report = (problem: string) => void

/** Reads every guide with the code of its layout. It throws when one is incomplete, so that none ships like that. */
export function generateGuides({ guidesDir, layoutsDir, framework, components }: GuideOptions): Guide[] {
  const ids = readdirSync(guidesDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort()
  const problems: string[] = []
  const guides = ids.flatMap((id): Guide[] => {
    const report: Report = (problem) => problems.push(`${id}: ${problem}`)
    const guide = readGuide(join(guidesDir, id, GUIDE_FILE), report)
    if (!guide) return []
    if (guide.id !== id) report(`its id is ${guide.id}, and its folder is called ${id}.`)
    for (const component of guide.components) if (components && !components.includes(component)) report(`there is no component ${component}.`)
    for (const other of guide.related) if (other === id || !ids.includes(other)) report(`${other} in related is not another guide.`)
    const code = guide.kind === 'layout' ? readCode(layoutsDir, id, CODE_FRAMEWORK[framework], report) : undefined
    return [{ ...guide, ...(code ? { code } : {}) }]
  })
  if (problems.length) throw new Error(`The guides are not complete.\n${problems.map((problem) => `  ${problem}`).join('\n')}`)
  return guides
}

function readGuide(file: string, report: Report): Guide | undefined {
  const read = existsSync(file) ? GUIDE.exec(readFileSync(file, 'utf8')) : null
  if (!read) return void report(`${GUIDE_FILE} is missing, or does not start with its fields between two lines of ---.`)
  const [, front, body] = read
  let fields: Record<string, unknown>
  try {
    // Every value is read as text, so a synonym may be `404`.
    fields = parse(front, { schema: 'failsafe' }) ?? {}
  } catch (error) {
    return void report(`its fields are not valid YAML: ${(error as Error).message}`)
  }
  const wrong = [
    ...TEXTS.filter((name) => !isText(fields[name])).map((name) => `${name} has to be text.`),
    ...LISTS.filter((name) => !Array.isArray(fields[name]) || !(fields[name] as unknown[]).every(isText)).map((name) => `${name} has to be a list of texts.`),
    ...Object.keys(fields).filter((name) => ![...TEXTS, ...LISTS].includes(name)).map((name) => `${name} is not a field of a guide.`),
  ]
  if (isText(fields.kind) && !Object.hasOwn(SECTIONS, fields.kind)) wrong.push(`kind is ${fields.kind}, and has to be ${Object.keys(SECTIONS).join(' or ')}.`)
  wrong.forEach(report)
  if (wrong.length) return undefined
  const guide = { ...(fields as unknown as Omit<Guide, 'text'>), text: body.trim() }
  checkSections(guide, report)
  return guide
}

function isText(value: unknown): value is string {
  return typeof value === 'string' && value.trim() !== ''
}

function checkSections({ kind, text }: Guide, report: Report): void {
  const sections = text.replace(CODE_BLOCK, '(code)').split(/^## +/m).slice(1).map((section) => section.split('\n'))
  const headings = sections.map(([heading]) => heading.trim())
  const wanted = SECTIONS[kind]
  if (headings.join('\n') !== wanted.join('\n')) report(`a ${kind} has the headings ${wanted.join(', ')}. This one has ${headings.join(', ') || 'none'}.`)
  for (const [heading, ...lines] of sections) if (!lines.join('').trim()) report(`nothing is written under ${heading.trim()}.`)
}

function readCode(layoutsDir: string, id: string, framework: CodeFramework, report: Report): GuideCode | undefined {
  const file = framework === 'react' ? join(id, 'screen.tsx') : `${id.replace(/-/g, '_')}.dart`
  const path = join(layoutsDir, file)
  if (!existsSync(path)) return void report(`its code is missing: ${path}`)
  const text = readFileSync(path, 'utf8').trimEnd()
  let screen: Screen
  try {
    screen = framework === 'react' ? readReact(text) : readDart(text, id)
  } catch (error) {
    return void report(`${file} cannot be read: ${(error as Error).message}`)
  }
  for (const source of screen.imports) if (!ALLOWED[framework].test(source)) report(`${file} imports ${source}, which an app that copies the code may not have.`)
  if (screen.missing) report(`${file} has no ${screen.missing}, which has to be the whole screen.`)
  return { framework, text }
}

interface Screen {
  imports: string[]
  /** What the file has to declare, when it does not. */
  missing?: string
}

/** Parsed, because a screen may show code that has imports and exports of its own. */
function readReact(text: string): Screen {
  const { body } = parseScript(text, { sourceType: 'module', plugins: ['typescript', 'jsx'] }).program
  return {
    imports: body.flatMap((node) => ('source' in node && node.source ? [node.source.value] : [])),
    missing: body.some(({ type }) => type === 'ExportDefaultDeclaration') ? undefined : 'default export',
  }
}

/** In Dart the class is named after the layout, because an import brings in every name of a file. */
function readDart(text: string, id: string): Screen {
  const name = `${id.split('-').map((word) => word[0].toUpperCase() + word.slice(1)).join('')}Layout`
  const { imports, classes } = scanDart(text)
  return { imports: imports.map(({ source }) => source), missing: classes.some((found) => found.name === name) ? undefined : `class ${name}` }
}
