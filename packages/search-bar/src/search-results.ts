import { generateId } from '@refraction-ui/shared'

const OPTION = '[role="option"]:not([aria-disabled="true"], [hidden])'

/** The list the field names in `aria-controls`. */
const listOf = (input: HTMLElement) =>
  input.ownerDocument.getElementById(input.getAttribute('aria-controls') ?? '')

/** The results that can be chosen: none while the list is hidden. */
function resultsOf(input: HTMLElement): HTMLElement[] {
  const list = listOf(input)
  return list && !list.hidden ? Array.from(list.querySelectorAll<HTMLElement>(OPTION)) : []
}

/**
 * Highlights one result, or none. The focus stays in the field, which names the
 * highlighted row for assistive technology.
 */
export function highlightSearchResult(input: HTMLElement, result?: HTMLElement): void {
  // A row that has been hidden since loses it too.
  for (const option of listOf(input)?.querySelectorAll('[data-highlighted]') ?? []) {
    if (option === result) continue
    option.removeAttribute('data-highlighted')
    option.removeAttribute('aria-selected')
  }
  if (!result) {
    input.removeAttribute('aria-activedescendant')
    return
  }
  result.id ||= generateId('rfr-search-result')
  result.setAttribute('data-highlighted', '')
  result.setAttribute('aria-selected', 'true')
  input.setAttribute('aria-activedescendant', result.id)
  result.scrollIntoView?.({ block: 'nearest' })
}

/**
 * What a key in the field does to the results below it: the arrows move the
 * highlight, Enter clicks the highlighted row. Returns whether the key was
 * theirs; without a highlight Enter is not, and searches.
 */
export function pressSearchResultsKey(
  input: HTMLElement,
  event: Pick<KeyboardEvent, 'key' | 'isComposing'>,
): boolean {
  // Someone who writes Japanese, for example, chooses a word with these keys.
  if (event.isComposing) return false
  const results = resultsOf(input)
  const current = results.findIndex((option) => option.hasAttribute('data-highlighted'))
  if (event.key === 'Enter') {
    if (current < 0) return false
    results[current].click()
    highlightSearchResult(input)
    return true
  }
  if ((event.key !== 'ArrowDown' && event.key !== 'ArrowUp') || results.length === 0) return false
  const next =
    event.key === 'ArrowDown' ? (current + 1) % results.length : (current <= 0 ? results.length : current) - 1
  highlightSearchResult(input, results[next])
  return true
}
