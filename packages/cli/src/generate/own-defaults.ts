import ts from 'typescript'

/** The defaults a component's own parameter list gives, by the name of the prop. */
export type OwnDefaults = Map<string, string>

/**
 * What each named function of some code gives its props when the caller says nothing, where
 * that is written as `true`, `false` or a number. A preset shares its props, and so their
 * docs table, with the component it wraps, and only its own code says where it differs.
 */
export function ownDefaultsOf(code: string[]): Map<string, OwnDefaults> {
  const found = new Map<string, OwnDefaults>()
  const visit = (node: ts.Node): void => {
    if ((ts.isFunctionDeclaration(node) || ts.isFunctionExpression(node)) && node.name) {
      const pattern = node.parameters[0]?.name
      if (pattern && ts.isObjectBindingPattern(pattern)) found.set(node.name.text, defaultsIn(pattern))
    }
    ts.forEachChild(node, visit)
  }
  for (const text of code) visit(ts.createSourceFile('component.tsx', text, ts.ScriptTarget.Latest, false, ts.ScriptKind.TSX))
  return found
}

function defaultsIn(pattern: ts.ObjectBindingPattern): OwnDefaults {
  const defaults: OwnDefaults = new Map()
  for (const { propertyName, name, initializer } of pattern.elements) {
    const prop = propertyName ?? name
    if (!initializer || !ts.isIdentifier(prop)) continue
    if (initializer.kind === ts.SyntaxKind.TrueKeyword) defaults.set(prop.text, 'true')
    else if (initializer.kind === ts.SyntaxKind.FalseKeyword) defaults.set(prop.text, 'false')
    else if (ts.isNumericLiteral(initializer)) defaults.set(prop.text, initializer.text)
  }
  return defaults
}
