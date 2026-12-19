import { parse, type ParserPlugin } from '@babel/parser'
import type * as t from '@babel/types'

export interface ImportedName {
  source: string
  /** The exported name, `default`, or `*` for a namespace. */
  name: string
  local: string
  line: number
  typeOnly: boolean
}

export interface Element {
  name: string
  line: number
  column: number
  /** Attributes written as plain text; one with a computed value is `undefined`. */
  attributes: Map<string, string | undefined>
}

export interface Literal {
  text: string
  line: number
  column: number
  /** Written as a value of a `style` object. */
  inStyle: boolean
}

export interface Declaration {
  name: string
  line: number
  column: number
  /** Other files can import it, so it is part of what the app shares. */
  exported: boolean
}

export interface Scan {
  imports: ImportedName[]
  elements: Element[]
  literals: Literal[]
  components: Declaration[]
  /** Rules switched off by a comment: for the whole file, or for one line. */
  ignoredInFile: Set<string>
  ignoredOnLine: Map<number, Set<string>>
  /** Set when the file could not be parsed. */
  error?: string
}

export const SCRIPT_FILE = /\.(tsx|jsx|ts|js|mts|mjs)$/
export const ASTRO_FILE = /\.astro$/
const COMPONENT = /^[A-Z][A-Za-z0-9]*$/
const IGNORE = /refraction-ignore-(file|next-line)((?:\s+[a-z][a-z-]*,?)*)/g

export function scanFile(path: string, source: string): Scan {
  return ASTRO_FILE.test(path) ? scanAstro(source) : scanScript(path, source)
}

function emptyScan(): Scan {
  return { imports: [], elements: [], literals: [], components: [], ignoredInFile: new Set(), ignoredOnLine: new Map() }
}

function scanScript(path: string, source: string): Scan {
  const scan = emptyScan()
  // `<T>value` is a cast in a .ts file and an element in a .tsx one.
  const plugins: ParserPlugin[] = ['typescript', 'decorators', ...(/\.m?ts$/.test(path) ? [] : (['jsx'] as const))]
  let file: t.File
  try {
    file = parse(source, { sourceType: 'module', allowReturnOutsideFunction: true, errorRecovery: true, plugins })
  } catch (error) {
    scan.error = (error as Error).message
    return scan
  }
  const exportedLater = new Set<string>()
  visit(file.program, scan, { topLevel: true, inStyle: false, exported: false, exportedLater })
  for (const component of scan.components) component.exported ||= exportedLater.has(component.name)
  readIgnores(source, scan)
  return scan
}

interface Place {
  topLevel: boolean
  inStyle: boolean
  /** Inside `export …`. */
  exported: boolean
  /** Names exported in a statement of their own: `export { Card }` and `export default Card`. */
  exportedLater: Set<string>
}

function visit(node: t.Node, scan: Scan, place: Place): void {
  switch (node.type) {
    case 'ImportDeclaration':
      readImport(node, scan)
      return
    case 'ExportNamedDeclaration':
      if (node.source) readReExport(node, scan)
      else for (const specifier of node.specifiers) if (specifier.type === 'ExportSpecifier') place.exportedLater.add(specifier.local.name)
      place = { ...place, exported: true }
      break
    case 'ExportDefaultDeclaration':
      if (node.declaration.type === 'Identifier') place.exportedLater.add(node.declaration.name)
      place = { ...place, exported: true }
      break
    case 'JSXElement':
      readElement(node.openingElement, scan)
      break
    case 'JSXAttribute':
      if (node.name.name === 'style') place = { ...place, inStyle: true }
      break
    case 'StringLiteral':
    case 'DirectiveLiteral':
      addLiteral(scan, node.value, node, place)
      return
    case 'TemplateElement':
      addLiteral(scan, node.value.cooked ?? node.value.raw, node, place)
      return
    case 'FunctionDeclaration':
    case 'ClassDeclaration':
      if (place.topLevel && node.id) addComponent(scan, node.id, place.exported)
      break
    case 'VariableDeclarator':
      if (place.topLevel && node.id.type === 'Identifier' && isComponentValue(node.init)) addComponent(scan, node.id, place.exported)
      break
  }
  const inner = /Function|Class|Method/.test(node.type) ? { ...place, topLevel: false } : place
  for (const child of childrenOf(node)) visit(child, scan, inner)
}

function childrenOf(node: t.Node): t.Node[] {
  const children: t.Node[] = []
  for (const [key, value] of Object.entries(node)) {
    if (key === 'loc' || key.endsWith('Comments') || key === 'extra' || key === 'errors') continue
    for (const child of Array.isArray(value) ? value : [value]) {
      if (child && typeof child === 'object' && typeof (child as t.Node).type === 'string') children.push(child as t.Node)
    }
  }
  return children
}

function position(node: t.Node): { line: number; column: number } {
  return { line: node.loc?.start.line ?? 1, column: (node.loc?.start.column ?? 0) + 1 }
}

function nameOf(node: t.Identifier | t.StringLiteral): string {
  return node.type === 'Identifier' ? node.name : node.value
}

function readImport(node: t.ImportDeclaration, scan: Scan): void {
  for (const specifier of node.specifiers) {
    const named = specifier.type === 'ImportSpecifier'
    scan.imports.push({
      source: node.source.value,
      name: named ? nameOf(specifier.imported) : specifier.type === 'ImportDefaultSpecifier' ? 'default' : '*',
      local: specifier.local.name,
      line: position(specifier).line,
      typeOnly: node.importKind === 'type' || (named && specifier.importKind === 'type'),
    })
  }
  if (!node.specifiers.length) {
    scan.imports.push({ source: node.source.value, name: '*', local: '', line: position(node).line, typeOnly: false })
  }
}

function readReExport(node: t.ExportNamedDeclaration, scan: Scan): void {
  for (const specifier of node.specifiers) {
    if (specifier.type !== 'ExportSpecifier') continue
    scan.imports.push({
      source: node.source!.value,
      name: nameOf(specifier.local as t.Identifier),
      local: nameOf(specifier.exported),
      line: position(specifier).line,
      typeOnly: node.exportKind === 'type' || specifier.exportKind === 'type',
    })
  }
}

function elementName(name: t.JSXOpeningElement['name']): string {
  if (name.type === 'JSXIdentifier') return name.name
  if (name.type === 'JSXNamespacedName') return `${name.namespace.name}:${name.name.name}`
  return `${elementName(name.object)}.${name.property.name}`
}

function readElement(opening: t.JSXOpeningElement, scan: Scan): void {
  const attributes = new Map<string, string | undefined>()
  for (const attribute of opening.attributes) {
    if (attribute.type !== 'JSXAttribute' || attribute.name.type !== 'JSXIdentifier') continue
    const value = attribute.value?.type === 'JSXExpressionContainer' ? attribute.value.expression : attribute.value
    attributes.set(attribute.name.name, value === null || value === undefined ? '' : value.type === 'StringLiteral' ? value.value : undefined)
  }
  scan.elements.push({ name: elementName(opening.name), ...position(opening), attributes })
}

function addLiteral(scan: Scan, text: string, node: t.Node, { inStyle }: Place): void {
  if (text.trim()) scan.literals.push({ text, ...position(node), inStyle })
}

function addComponent(scan: Scan, id: t.Identifier, exported: boolean): void {
  if (COMPONENT.test(id.name)) scan.components.push({ name: id.name, ...position(id), exported })
}

/** `forwardRef(…)`, `memo(…)` and a plain function can be a component; `Size = 4` can not. */
function isComponentValue(node: t.Expression | null | undefined): boolean {
  if (!node) return false
  if (node.type === 'CallExpression') {
    const callee = node.callee.type === 'MemberExpression' ? node.callee.property : node.callee
    return callee.type === 'Identifier' && /^(forwardRef|memo|styled|lazy)$/.test(callee.name)
  }
  return node.type === 'ArrowFunctionExpression' || node.type === 'FunctionExpression' || node.type === 'ClassExpression'
}

/** Reads the `refraction-ignore-file` and `refraction-ignore-next-line` comments of any language. */
export function readIgnores(source: string, scan: Pick<Scan, 'ignoredInFile' | 'ignoredOnLine'>): void {
  if (!source.includes('refraction-ignore-')) return
  source.split('\n').forEach((text, index) => {
    for (const [, scope, names] of text.matchAll(IGNORE)) {
      const rules = names.split(/[\s,]+/).filter(Boolean)
      // The comment is on line index + 1, so the next line is index + 2.
      const ignored = scope === 'file' ? scan.ignoredInFile : (scan.ignoredOnLine.get(index + 2) ?? new Set<string>())
      rules.forEach((rule) => ignored.add(rule))
      if (scope === 'next-line') scan.ignoredOnLine.set(index + 2, ignored)
    }
  })
}

const FRONTMATTER = /^(\s*---\r?\n)([\s\S]*?)\r?\n---/
const NOT_TEMPLATE = /<!--[\s\S]*?-->|<(script|style)\b[\s\S]*?<\/\1>/g
const TAG = /<([A-Za-z][\w.:-]*)((?:\s+[\w:@.-]+(?:=(?:"[^"]*"|'[^']*'|\{[^}]*\}))?)*)/g
const ATTRIBUTE = /([\w:@.-]+)(?:=(?:"([^"]*)"|'([^']*)'|(\{)))?/g

/** An Astro file is TypeScript between fences, then HTML with expressions. */
function scanAstro(source: string): Scan {
  const match = FRONTMATTER.exec(source)
  const scan = match ? scanScript('frontmatter.ts', blank(match[1]) + match[2]) : emptyScan()
  readIgnores(source, scan)
  const start = match ? match[0].length : 0
  const template = (blank(source.slice(0, start)) + source.slice(start)).replace(NOT_TEMPLATE, blank)
  const positionAt = (offset: number) => {
    const before = template.slice(0, offset).split('\n')
    return { line: before.length, column: before[before.length - 1].length + 1 }
  }
  for (const tag of template.matchAll(TAG)) {
    const attributes = new Map<string, string | undefined>()
    for (const [, name, double, single, expression] of tag[2].matchAll(ATTRIBUTE)) {
      const text = expression ? undefined : (double ?? single ?? '')
      attributes.set(name, text)
      if (text) scan.literals.push({ text, ...positionAt(tag.index), inStyle: name === 'style' })
    }
    scan.elements.push({ name: tag[1], ...positionAt(tag.index), attributes })
  }
  return scan
}

/** Spaces in place of text, so what follows keeps its line and column. */
function blank(text: string): string {
  return text.replace(/[^\n]/g, ' ')
}
