import ts from 'typescript'

/** Thrown for an expression whose value is not written down in the source. */
export class NotLiteral extends Error {}

/**
 * Reads the value of an expression made of literals, such as a props array in a docs page.
 * `scope` resolves the page's own top-level constants.
 */
export function readLiteral(node: ts.Expression, scope: Map<string, ts.Expression>): unknown {
  if (ts.isStringLiteralLike(node)) return node.text
  if (ts.isNumericLiteral(node)) return Number(node.text)
  if (node.kind === ts.SyntaxKind.TrueKeyword) return true
  if (node.kind === ts.SyntaxKind.FalseKeyword) return false
  if (node.kind === ts.SyntaxKind.NullKeyword) return null
  if (ts.isParenthesizedExpression(node) || ts.isAsExpression(node) || ts.isSatisfiesExpression(node)) {
    return readLiteral(node.expression, scope)
  }
  if (ts.isIdentifier(node)) {
    const value = scope.get(node.text)
    if (!value) throw new NotLiteral(node.text)
    return readLiteral(value, scope)
  }
  if (ts.isBinaryExpression(node) && node.operatorToken.kind === ts.SyntaxKind.PlusToken) {
    return String(readLiteral(node.left, scope)) + String(readLiteral(node.right, scope))
  }
  if (ts.isTemplateExpression(node)) {
    return node.templateSpans.reduce(
      (text, span) => text + String(readLiteral(span.expression, scope)) + span.literal.text,
      node.head.text,
    )
  }
  if (ts.isArrayLiteralExpression(node)) {
    return node.elements.flatMap((element) => {
      if (!ts.isSpreadElement(element)) return [readLiteral(element, scope)]
      const spread = readLiteral(element.expression, scope)
      if (!Array.isArray(spread)) throw new NotLiteral(element.getText())
      return spread
    })
  }
  if (ts.isObjectLiteralExpression(node)) return readObject(node, scope)
  throw new NotLiteral(node.getText())
}

function readObject(node: ts.ObjectLiteralExpression, scope: Map<string, ts.Expression>) {
  const object: Record<string, unknown> = {}
  for (const property of node.properties) {
    if (ts.isSpreadAssignment(property)) {
      Object.assign(object, readLiteral(property.expression, scope))
    } else if (ts.isShorthandPropertyAssignment(property)) {
      object[property.name.text] = readLiteral(property.name, scope)
    } else if (ts.isPropertyAssignment(property) && !ts.isComputedPropertyName(property.name)) {
      object[property.name.text] = readLiteral(property.initializer, scope)
    } else {
      throw new NotLiteral(property.getText())
    }
  }
  return object
}

/** The value, or `undefined` when the expression is not made of literals. */
export function tryReadLiteral(node: ts.Expression, scope: Map<string, ts.Expression>): unknown {
  try {
    return readLiteral(node, scope)
  } catch (error) {
    if (error instanceof NotLiteral) return undefined
    throw error
  }
}
