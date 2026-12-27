import type { Context } from '../context.js'
import { withPage } from '../browser/page.js'
import { CliError, type Result } from '../io.js'
import { readFacts } from '../review/reader.js'
import { judge, RULES, ruleNamed, type Finding, type RuleName } from '../review/rules.js'
import { count } from '../text.js'
import { arrive, readUrl, readView, type PageOptions } from './browse.js'

export interface ReviewOptions extends PageOptions {
  rule?: string[]
  all?: boolean
  strict?: boolean
}

/** Enough to work through in one go. An agent pays for every line it reads. */
const LISTED = 50

/** `refraction review <url>` */
export async function review(context: Context, address: string, options: ReviewOptions): Promise<Result> {
  const url = readUrl(address)
  const only = options.rule?.map(ruleNamed)
  const { facts, errors } = await withPage(context.io, readView(options), async (page) => {
    await arrive(page, url, options)
    return { facts: await readFacts(page), errors: page.errors }
  })
  if (facts.drawn) throw new CliError('This page is drawn on a canvas, so there are no elements to measure.', 'Look at it with `refraction screen`.')
  return reviewResult(url, judge(facts, { only, each: options.all }), { ...options, pageErrors: errors })
}

/** What the command answers with, given what was found. */
export function reviewResult(url: string, findings: Finding[], { all, strict, pageErrors = [] }: Pick<ReviewOptions, 'all' | 'strict'> & { pageErrors?: string[] } = {}): Result {
  const total = (some: Finding[]) => some.reduce((sum, { alike }) => sum + 1 + alike, 0)
  const errors = total(findings.filter(({ severity }) => severity === 'error'))
  const warnings = total(findings) - errors
  const rules: Partial<Record<RuleName, number>> = {}
  for (const { rule, alike } of findings) rules[rule] = (rules[rule] ?? 0) + 1 + alike
  // The rules are in the order of how bad it is, so what is cut off is never the worst.
  const listed = all ? findings : findings.slice(0, LISTED)
  const omitted = findings.length - listed.length
  return {
    data: { url, errors, warnings, rules, findings: listed, omitted, pageErrors },
    text: [
      ...blocks(listed),
      ...(omitted ? [`${omitted} more are not listed. Narrow it with --rule, or list them with --all.`] : []),
      ...(pageErrors.length ? [[`The page reported ${count(pageErrors.length, 'error')}:`, ...pageErrors.map((error) => `  ${error}`)].join('\n')] : []),
      `${count(errors, 'error')} and ${count(warnings, 'warning')} on ${url}.`,
    ].join('\n\n'),
    exitCode: errors > 0 || (strict && warnings > 0) ? 1 : 0,
  }
}

/** One block for each rule, so that what it is about and its guide are said once. */
function blocks(findings: Finding[]): string[] {
  return [...Map.groupBy(findings, ({ rule }) => rule)].map(([rule, group]) => {
    const { severity, about, guide } = RULES[rule]
    const lines = group.map(({ element, box, message, alike }) => `  ${element} @${box.x},${box.y} ${box.width}x${box.height}: ${message}${alike ? ` ${alike} more like it.` : ''}`)
    return [`${severity} ${rule}: ${about} See \`refraction guide ${guide}\`.`, ...lines].join('\n')
  })
}
