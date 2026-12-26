import ts from 'typescript'
import { markDeprecated } from '../catalog/deprecated.js'
import type { Part, Prop, TypeShape } from '../catalog/types.js'
import { ASTRO_COMPONENT } from './program.js'

export interface ReadExport {
  name: string
  /** The private package it comes from, such as `react-button`. */
  origin: string
  typeOnly: boolean
  part?: Omit<Part, 'from'>
  types: TypeShape[]
}

const COMPONENT_NAME = /^[A-Z][A-Za-z0-9]*[a-z]/
const FORMAT = ts.TypeFormatFlags.NoTruncation | ts.TypeFormatFlags.UseAliasDefinedOutsideCurrentScope
const RENDERS = /Element|ReactNode|ReactPortal/
const MAX_UNION_MEMBERS = 40

/** Every export of one entry file, with the props of the ones that are components. */
export function readExports(program: ts.Program, entry: string, isLibraryFile: (path: string) => boolean, originOf: (path: string) => string): ReadExport[] {
  const checker = program.getTypeChecker()
  const file = program.getSourceFile(entry)
  const module = file && checker.getSymbolAtLocation(file)
  if (!module) throw new Error(`${entry} is not a module`)

  return checker.getExportsOfModule(module).map((exported) => {
    const symbol = exported.flags & ts.SymbolFlags.Alias ? checker.getAliasedSymbol(exported) : exported
    const declaration = symbol.declarations?.[0]
    const origin = declaration ? originOf(declaration.getSourceFile().fileName) : ''
    const typeOnly = !(symbol.flags & ts.SymbolFlags.Value)
    const read: ReadExport = { name: exported.name, origin, typeOnly, types: [] }
    if (typeOnly || !declaration || !COMPONENT_NAME.test(exported.name)) return read

    const props = componentProps(checker, symbol, declaration)
    if (props === undefined) return read
    const shapes = new Map<string, TypeShape>()
    const reader = new PropReader(checker, declaration, isLibraryFile, shapes)
    const own = props ? reader.read(props) : []
    const element = props && elementOf(checker, props, declaration)
    read.part = {
      name: exported.name,
      ...described(checker, symbol, summarise(exported.name, documentation(checker, symbol))),
      ...(element ? { element } : {}),
      props: own,
    }
    read.types = [...shapes.values()].sort((a, b) => a.name.localeCompare(b.name))
    return read
  })
}

/** The props type of a component; `null` when it takes none; `undefined` when it is not one. */
function componentProps(checker: ts.TypeChecker, symbol: ts.Symbol, declaration: ts.Declaration): ts.Type | null | undefined {
  const type = checker.getTypeOfSymbolAtLocation(symbol, declaration)
  const instance = type.getConstructSignatures()[0]?.getReturnType()
  const classProps = instance?.getProperty('render') && instance.getProperty('props')
  if (classProps) return checker.getTypeOfSymbolAtLocation(classProps, declaration)
  const signature = type.getCallSignatures()[0]
  if (!signature) return undefined
  const isAstro = ts.isFunctionDeclaration(declaration) && declaration.name?.text === ASTRO_COMPONENT
  const isReact = RENDERS.test(checker.typeToString(signature.getReturnType())) || !!type.getProperty('$$typeof')
  const rendersNothing = signature.getReturnType().flags & ts.TypeFlags.Null
  if (!isAstro && !isReact && !rendersNothing) return undefined
  const parameter = signature.parameters[0]
  return parameter ? checker.getTypeOfSymbolAtLocation(parameter, declaration) : null
}

function elementOf(checker: ts.TypeChecker, props: ts.Type, at: ts.Node): string | undefined {
  const handler = props.getProperty('onClickCapture')
  if (!handler) return undefined
  const text = checker.typeToString(checker.getTypeOfSymbolAtLocation(handler, at), undefined, FORMAT)
  return /MouseEventHandler<(\w+)>/.exec(text)?.[1]
}

function documentation(checker: ts.TypeChecker, symbol: ts.Symbol): string {
  return ts.displayPartsToString(symbol.getDocumentationComment(checker)).trim()
}

/** What it says about itself, with what to use instead in front when it is deprecated. */
function described(checker: ts.TypeChecker, symbol: ts.Symbol, text = documentation(checker, symbol)): { description?: string } {
  const tag = symbol.getJsDocTags(checker).find(({ name }) => name === 'deprecated')
  const instead = tag ? ts.displayPartsToString(tag.text).trim() : ''
  const description = markDeprecated(Boolean(tag), [instead, text].filter(Boolean).join(' '))
  return description ? { description } : {}
}

/** What a component is, without its own name in front; the paragraphs after are about how it is built. */
function summarise(name: string, description: string): string {
  const text = description.split(/\n\s*\n/)[0].replace(/\s+/g, ' ')
  const about = new RegExp(`^${name}(?: component)?\\s*[—–:-]\\s*`).exec(text)?.[0]
  const rest = text.slice(about?.length ?? 0)
  return rest.charAt(0).toUpperCase() + rest.slice(1)
}

class PropReader {
  /** Types refer to themselves and to each other, so each is followed once. */
  private readonly seen = new Set<ts.Type>()

  constructor(
    private readonly checker: ts.TypeChecker,
    private readonly at: ts.Node,
    private readonly isLibraryFile: (path: string) => boolean,
    private readonly shapes: Map<string, TypeShape>,
  ) {}

  /** The members the library declares itself; the DOM's own attributes are left out. */
  read(type: ts.Type): Prop[] {
    const props = type
      .getApparentProperties()
      .filter((property) => property.declarations?.some((declaration) => this.isLibraryFile(declaration.getSourceFile().fileName)))
      .map((property) => this.readProp(property))
    return [...props.filter((prop) => prop.required), ...props.filter((prop) => !prop.required)]
  }

  private readProp(property: ts.Symbol): Prop {
    const type = this.checker.getTypeOfSymbolAtLocation(property, this.at)
    const required = !(property.flags & ts.SymbolFlags.Optional)
    const defaultTag = property.getJsDocTags(this.checker).find((tag) => tag.name === 'default' || tag.name === 'defaultValue')
    const defaultText = defaultTag && ts.displayPartsToString(defaultTag.text).trim()
    this.collect(type, true)
    for (const declaration of property.declarations ?? []) this.collectAliases(declaration, true)
    return {
      name: property.name,
      type: this.print(type, required),
      required,
      ...(defaultText ? { default: defaultText } : {}),
      ...described(this.checker, property),
    }
  }

  /** `ButtonSize | undefined` says little; the values it allows say everything. */
  private print(type: ts.Type, required: boolean): string {
    const members = type.isUnion() ? type.types : [type]
    const present = required ? members : members.filter((member) => !(member.flags & ts.TypeFlags.Undefined))
    if (present.length > 1 && present.length <= MAX_UNION_MEMBERS && present.every((member) => member.isStringLiteral() || member.isNumberLiteral())) {
      return present.map((member) => this.checker.typeToString(member)).join(' | ')
    }
    const text = this.checker.typeToString(type, this.at, FORMAT)
    return required ? text : text.replace(/^undefined \| | \| undefined$/g, '').replace(/^\((.*)\)$/s, (whole, inner: string) => (balanced(inner) ? inner : whole))
  }

  /**
   * Records the shape of every library type a prop leads to. A list of values that is the
   * prop's own type is printed in full; anywhere deeper only its name is.
   */
  private collect(type: ts.Type, isWholeType = false): void {
    if (this.seen.has(type) || (isWholeType && this.isValueList(type))) return
    this.seen.add(type)
    const name = type.aliasSymbol?.name ?? type.symbol?.name
    const symbol = type.aliasSymbol ?? type.symbol
    const declaration = symbol?.declarations?.[0]
    const ours = declaration && this.isLibraryFile(declaration.getSourceFile().fileName)
    if (ours && name && !name.startsWith('__') && !this.shapes.has(name)) {
      if (ts.isInterfaceDeclaration(declaration) || (ts.isTypeAliasDeclaration(declaration) && ts.isTypeLiteralNode(declaration.type))) {
        const shape: TypeShape = { name }
        this.shapes.set(name, shape)
        shape.members = this.read(type)
      } else if (ts.isTypeAliasDeclaration(declaration)) {
        this.recordAlias(declaration)
      }
    }
    if (type.isUnionOrIntersection()) type.types.forEach((member) => this.collect(member))
    for (const argument of [...(type.aliasTypeArguments ?? []), ...this.typeArguments(type)]) this.collect(argument)
    // An object written in place is printed in place, and what it holds is followed.
    if (ours && name === '__type') this.read(type)
    if (ours) this.collectSignature(type)
  }

  /**
   * Records the aliases written in a piece of source. A type made of nothing but text, or with
   * `undefined` mixed in, no longer knows its alias, and only the source still has the name.
   */
  private collectAliases(node: ts.Node, isWholeType = false): void {
    if (ts.isTypeReferenceNode(node)) {
      const symbol = this.checker.getSymbolAtLocation(node.typeName)
      const target = symbol && symbol.flags & ts.SymbolFlags.Alias ? this.checker.getAliasedSymbol(symbol) : symbol
      const declaration = target?.declarations?.[0]
      const isOwnType = isWholeType && this.isValueList(this.checker.getTypeFromTypeNode(node))
      if (declaration && ts.isTypeAliasDeclaration(declaration) && !isOwnType) this.recordAlias(declaration)
    }
    const direct = ts.isPropertySignature(node) || ts.isPropertyDeclaration(node) || ts.isMethodSignature(node)
    ts.forEachChild(node, (child) => this.collectAliases(child, isWholeType && direct && child === node.type))
  }

  private recordAlias(declaration: ts.TypeAliasDeclaration): void {
    const name = declaration.name.text
    if (this.shapes.has(name) || ts.isTypeLiteralNode(declaration.type) || !this.isLibraryFile(declaration.getSourceFile().fileName)) return
    this.shapes.set(name, { name, definition: declaration.type.getText().replace(/\s+/g, ' ') })
    this.collectAliases(declaration.type)
  }

  private collectSignature(type: ts.Type): void {
    for (const signature of type.getCallSignatures()) {
      for (const parameter of signature.parameters) this.collect(this.checker.getTypeOfSymbolAtLocation(parameter, this.at))
      this.collect(signature.getReturnType())
    }
  }

  private typeArguments(type: ts.Type): readonly ts.Type[] {
    const isReference = type.flags & ts.TypeFlags.Object && (type as ts.ObjectType).objectFlags & ts.ObjectFlags.Reference
    return isReference ? this.checker.getTypeArguments(type as ts.TypeReference) : []
  }

  private isValueList(type: ts.Type): boolean {
    return type.isUnion() && type.types.every((member) => member.isStringLiteral() || member.isNumberLiteral() || member.flags & ts.TypeFlags.Undefined)
  }
}

/** Whether the parentheses in `text` pair up, so an outer pair around it is redundant. */
function balanced(text: string): boolean {
  let depth = 0
  for (const character of text) {
    if (character === '(') depth++
    if (character === ')' && --depth < 0) return false
  }
  return depth === 0
}
