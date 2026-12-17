import ts from 'typescript'
import { tryReadLiteral } from './literal.js'
import type { Example, Framework } from '../catalog/types.js'

export interface PropRow {
  name: string
  default?: string
  description?: string
}

export interface PropsTable {
  heading: string
  rows: PropRow[]
}

export interface DocsPage {
  title: string
  summary: string
  tables: PropsTable[]
  usage: string[]
  examples: Example[]
}

interface Section {
  heading: string
  description: string
}

const HEADINGS = new Set(['h1', 'h2', 'h3', 'h4'])
const EXAMPLES_MODULE = './examples'
/** Docs pages hold this in place of code an adapter does not have yet. */
const PLACEHOLDER = /^<!--.*-->$/s

/** Reads one `docs-site/src/app/components/<id>/page.tsx`. */
export function readDocsPage(source: string, framework: Framework): DocsPage {
  const file = ts.createSourceFile('page.tsx', source, ts.ScriptTarget.ES2022, true, ts.ScriptKind.TSX)
  const scope = new Map<string, ts.Expression>()
  const exampleNames = new Set<string>()
  for (const statement of file.statements) {
    if (ts.isVariableStatement(statement)) {
      for (const declaration of statement.declarationList.declarations) {
        if (ts.isIdentifier(declaration.name) && declaration.initializer) {
          scope.set(declaration.name.text, declaration.initializer)
        }
      }
    }
    if (ts.isImportDeclaration(statement) && (statement.moduleSpecifier as ts.StringLiteral).text === EXAMPLES_MODULE) {
      const named = statement.importClause?.namedBindings
      if (named && ts.isNamedImports(named)) named.elements.forEach((element) => exampleNames.add(element.name.text))
    }
  }

  const page: DocsPage = { title: '', summary: '', tables: [], usage: [], examples: [] }
  let section: Section = { heading: '', description: '' }

  const visit = (node: ts.Node): void => {
    if (!ts.isJsxElement(node) && !ts.isJsxSelfClosingElement(node)) {
      ts.forEachChild(node, visit)
      return
    }
    const opening = ts.isJsxElement(node) ? node.openingElement : node
    const tag = opening.tagName.getText()
    const attribute = (name: string) => readAttribute(opening, name, scope)

    if (HEADINGS.has(tag)) {
      section = { heading: jsxText(node), description: '' }
      if (tag === 'h1') page.title = section.heading
      return
    }
    if (tag === 'p') {
      const text = jsxText(node)
      if (page.title && !page.summary) page.summary = text
      else if (!section.description) section.description = text
      return
    }
    if (tag === 'PropsTable') {
      const rows = attribute('props')
      if (Array.isArray(rows)) page.tables.push({ heading: section.heading, rows: rows as PropRow[] })
      return
    }
    if (tag === 'CodeBlock') {
      const frameworks = attribute('frameworks') as Partial<Record<Framework, string>> | undefined
      const code = frameworks ? frameworks[framework] : framework === 'react' ? attribute('code') : undefined
      if (typeof code === 'string' && !PLACEHOLDER.test(code.trim())) page.usage.push(code.trim())
      return
    }
    if (exampleNames.has(tag)) {
      page.examples.push(readExample(tag, opening, section, page, scope))
      return
    }
    ts.forEachChild(node, visit)
  }
  visit(file)
  return page
}

function readExample(
  component: string,
  opening: ts.JsxOpeningLikeElement,
  section: Section,
  page: DocsPage,
  scope: Map<string, ts.Expression>,
): Example {
  const props: Record<string, unknown> = {}
  for (const property of opening.attributes.properties) {
    if (!ts.isJsxAttribute(property)) continue
    const name = property.name.getText()
    props[name] = readAttribute(opening, name, scope)
  }
  const title = section.heading && section.heading !== page.title ? section.heading : 'Overview'
  const wanted = typeof props.section === 'string' ? props.section : slug(title)
  const taken = page.examples.filter((example) => example.id === wanted || example.id.startsWith(`${wanted}-`)).length
  return {
    id: taken ? `${wanted}-${taken + 1}` : wanted,
    title,
    ...(section.description ? { description: section.description } : {}),
    component,
    props,
  }
}

function readAttribute(opening: ts.JsxOpeningLikeElement, name: string, scope: Map<string, ts.Expression>): unknown {
  for (const property of opening.attributes.properties) {
    if (!ts.isJsxAttribute(property) || property.name.getText() !== name) continue
    if (!property.initializer) return true
    if (ts.isStringLiteral(property.initializer)) return property.initializer.text
    const expression = (property.initializer as ts.JsxExpression).expression
    return expression && tryReadLiteral(expression, scope)
  }
  return undefined
}

const ENTITIES: Record<string, string> = { quot: '"', apos: "'", lt: '<', gt: '>', nbsp: ' ', amp: '&', mdash: '—', ndash: '–', rarr: '→', hellip: '…', ldquo: '“', rdquo: '”', lsquo: '‘', rsquo: '’', times: '×' }

/** An element's text as a reader sees it, without its markup. */
function jsxText(node: ts.Node): string {
  let text = ''
  const visit = (child: ts.Node): void => {
    if (ts.isJsxText(child)) {
      // JSX drops a line break and the indentation around it.
      text += child.text.replace(/\s*\n\s*/g, (gap, offset: number) =>
        offset === 0 || offset + gap.length === child.text.length ? '' : ' ',
      )
      return
    }
    if (ts.isJsxExpression(child)) {
      if (child.expression && ts.isStringLiteralLike(child.expression)) text += child.expression.text
      return
    }
    if (ts.isJsxElement(child)) child.children.forEach(visit)
  }
  visit(node)
  return text
    .replace(/&#(\d+);/g, (_, code: string) => String.fromCodePoint(Number(code)))
    .replace(/&([a-z]+);/g, (entity, name: string) => ENTITIES[name] ?? entity)
    .replace(/\s+/g, ' ')
    .trim()
}

export function slug(text: string): string {
  return text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
}
