import { codeToHtml, createCssVariablesTheme } from 'shiki'

const variablePrefix = '--code-'
const theme = createCssVariablesTheme({ name: 'tokens', variablePrefix, fontStyle: true })

/**
 * Scopes that name a stretch of code and not a word in it, such as everything
 * after the colon in CSS. A colour for one runs over the brackets, dots and
 * names inside, so only the words in it have one.
 */
const stretches = [
  'meta.function-call',
  'meta.function-call.arguments',
  'meta.instance.constructor',
  'meta.property-name',
  'meta.property-value',
]

const tokens = {
  ...theme,
  tokenColors: [
    ...(theme.tokenColors ?? []),
    { scope: stretches, settings: { foreground: `var(${variablePrefix}foreground)` } },
    { scope: 'constant.other.color', settings: { foreground: `var(${variablePrefix}token-constant)` } },
  ],
}

/**
 * No limit on the time for a line. Past the limit the highlighter leaves a line
 * in the middle, and everything after it is drawn as if it were still inside.
 * On a busy machine that happens to any code, and the first long CSS block is
 * the likeliest, as it compiles the most patterns.
 */
const tokenizeTimeLimit = 0

/** The code as HTML, coloured by the `--code-*` custom properties around it. */
export function highlight(source: string, language: string): Promise<string> {
  return (
    codeToHtml(source, { lang: language, theme: tokens, tokenizeTimeLimit })
      // An unknown language is shown as it is written.
      .catch(() => codeToHtml(source, { lang: 'text', theme: tokens }))
  )
}
