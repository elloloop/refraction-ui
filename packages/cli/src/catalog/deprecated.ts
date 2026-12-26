/** The mark stays in the first sentence, which is all that a list of parts shows. */
export function markDeprecated(deprecated: boolean | undefined, text: string): string {
  return deprecated ? (text ? `Deprecated: ${text}` : 'Deprecated.') : text
}

/** Whether a part, an option or a type is only there for code that uses it already. */
export function isDeprecated({ description }: { description?: string }): boolean {
  return /^Deprecated[.:]/.test(description ?? '')
}
