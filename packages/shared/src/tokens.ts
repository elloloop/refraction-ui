/** Defines the CSS custom properties a component reads */
export interface TokenContract {
  /** Component name */
  name: string
  /** Map of token name → CSS custom property info */
  tokens: Record<string, TokenDefinition>
}

export interface TokenDefinition {
  /** CSS custom property name (e.g., '--rfr-button-bg') */
  variable: string
  /**
   * What the component uses when the variable is not set, written as in its
   * class: `_` for a space, and none around the operators of a `calc()`.
   */
  fallback: string
  /** Description of what this token controls */
  description?: string
}
