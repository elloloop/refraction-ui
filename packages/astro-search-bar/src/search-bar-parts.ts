const RESULTS = /<ul data-rfr-search-results(?: id="([^"]*)")?/

/**
 * Gives the list of results the id the input controls. A list with an id of
 * its own keeps it. Without a list there is no id.
 */
export function connectResults(html: string, id: string): { html: string; id?: string } {
  const found = RESULTS.exec(html)
  if (!found) return { html }
  return found[1] ? { html, id: found[1] } : { html: html.replace(RESULTS, `$& id="${id}"`), id }
}
