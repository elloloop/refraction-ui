export interface CodeBlockAPI {
  dataAttributes: Record<string, string>
}

export function createCodeBlock(): CodeBlockAPI {
  return { dataAttributes: { 'data-slot': 'code-block' } }
}

export function createCodeBlockHeader(): CodeBlockAPI {
  return { dataAttributes: { 'data-slot': 'code-block-header' } }
}

export function createCodeBlockContent(): CodeBlockAPI {
  return { dataAttributes: { 'data-slot': 'code-block-content' } }
}

/** What the copy button says, before and after. */
export const codeBlockCopyLabels = { copy: 'Copy', copied: 'Copied' }

/** The icons of the copy button, drawn as lines in a box of 24. */
export const codeBlockCopyIconPaths = {
  copy: 'M10 8h10a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H10a2 2 0 0 1-2-2V10a2 2 0 0 1 2-2ZM4 16a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2',
  copied: 'M20 6 9 17l-5-5',
}

/** How long, in milliseconds, the copy button says that it did its work. */
export const codeBlockCopiedDuration = 2000

/**
 * What a screen reader calls the code when it takes the focus to be scrolled:
 * the `label`, else the language, else "Code".
 */
export const codeBlockLabel = (label?: string, language?: string): string => label || language || 'Code'
