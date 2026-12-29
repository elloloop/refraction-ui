import { generateId } from '@refraction-ui/shared'

/** A part that is not yet tied to the other: its hook is its first attribute. */
const PART = /<([a-z][\w-]*) data-rfr-tooltip-(trigger|content)(?:="([^"]*)")?((?:[^>"]|"[^"]*")*)/g

/**
 * Astro draws a part without telling it what is around it. So the tip reads
 * its finished parts, ties the trigger to the content and shows the content if
 * it is open from the start.
 *
 * A finished part has another attribute in front of its hook. That is how a
 * tip passes over the parts of another one inside it.
 */
export function connectParts(html: string, isOpen: boolean): string {
  // A page may have its own id on the content, to link to it.
  const own = [...html.matchAll(PART)].find(([, , part, id]) => part === 'content' && id)?.[3]
  const id = own ?? generateId('rfr-tooltip')
  const tied = html.replace(PART, (_, tag: string, part: string, _own, rest: string) =>
    part === 'trigger'
      ? /\s(?:aria-describedby|data-rfr-tooltip-undescribed)\b/.test(rest)
        ? `<${tag} data-rfr-tooltip-tied data-rfr-tooltip-trigger${rest}`
        : `<${tag} aria-describedby="${id}" data-rfr-tooltip-trigger${rest}`
      : `<${tag} id="${id}" data-state="${isOpen ? 'open' : 'closed'}" data-rfr-tooltip-content${isOpen ? rest.replace(/ hidden(?= |$)/, '') : rest}`,
  )
  // A screen reader says the tip with what has the focus: the control in the trigger.
  const control = new RegExp(
    `(aria-describedby="${id}" data-rfr-tooltip-trigger(?:[^>"]|"[^"]*")*>(?:\\s|<!--[^]*?-->|<(?:div|span)\\b(?:[^>"]|"[^"]*")*>)*<(?:button|a|input|select|textarea|summary))\\b(?!(?:[^>"]|"[^"]*")*\\saria-describedby=)`,
    'g',
  )
  return tied.replace(control, `$1 aria-describedby="${id}"`)
}
