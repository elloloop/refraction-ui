const TAG = '(?:"[^"]*"|[^">])*'
const VALUE = new RegExp(`<span data-rfr-select-value-text(?: data-placeholder="(auto|own)")?(${TAG})>([\\s\\S]*?)</span>`, 'g')
const TRIGGER = /<button data-rfr-select-trigger(?: id="([^"]*)")?/
const CONTENT = new RegExp(`<div data-rfr-select-content(?: id="([^"]*)")?(?=(${TAG})>)`)
const ITEM = new RegExp(`<div data-rfr-select-item="([^"]*)" aria-selected="false"(${TAG})>([\\s\\S]*?)(?=<svg data-rfr-select-check)`, 'g')

const attribute = (text: string) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;')

interface Select {
  value: string | undefined
  /** Markup shown while nothing is chosen. */
  placeholder: string
  disabled: boolean
  ids: { trigger: string; content: string }
}

/**
 * Astro draws a part without telling it what is around it. So the select reads
 * its finished parts, marks the chosen item, shows its label in the trigger and
 * ties the trigger to the list. A page may have its own id on either, to link
 * to it.
 */
export function connectParts(html: string, { value, placeholder, disabled, ids }: Select): string {
  const triggerId = TRIGGER.exec(html)?.[1] ?? ids.trigger
  const contentId = CONTENT.exec(html)?.[1] ?? ids.content
  let label: string | undefined

  return html
    .replace(ITEM, (item, name: string, rest: string, content: string) => {
      if (value === undefined || name !== attribute(value)) return item
      label = content.trim()
      return `<div data-rfr-select-item="${name}" aria-selected="true" data-state="checked"${rest.replace('class="', 'class="font-medium ')}>${content}`
    })
    .replace(VALUE, (_text, words: 'auto' | 'own' | undefined, rest: string, own: string) =>
      label !== undefined || !words
        ? `<span data-rfr-select-value-text${rest}>${label ?? own}</span>`
        : `<span data-rfr-select-value-text data-placeholder=""${rest}>${words === 'auto' ? placeholder : own}</span>`,
    )
    .replace(
      TRIGGER,
      `<button data-rfr-select-trigger id="${triggerId}" aria-controls="${contentId}"${disabled ? ' disabled aria-disabled="true" data-disabled=""' : ''}`,
    )
    .replace(CONTENT, (_part, _id, rest: string) =>
      `<div data-rfr-select-content id="${contentId}"${/ aria-label(ledby)?=/.test(rest) ? '' : ` aria-labelledby="${triggerId}"`}`,
    )
}
