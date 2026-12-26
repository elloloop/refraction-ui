/**
 * The opening tag of the first element that has all of these attributes, in
 * whatever order they are written. A string is looked for as it is.
 */
export function openTag(html: string, name: string, ...attributes: (string | RegExp)[]): string {
  const tags = html.match(new RegExp(`<${name}\\b(?:[^>"]|"[^"]*")*>`, 'g')) ?? []
  const found = tags.find((tag) =>
    attributes.every((wanted) => (typeof wanted === 'string' ? tag.includes(wanted) : wanted.test(tag))),
  )
  if (!found) throw new Error(`no <${name}> with ${attributes.join(' ')} in ${html}`)
  return found
}

/** The same page with each `>` of a class such as `[&>svg]:size-4` written as `&gt;`, so that `[^>]*` stays inside of one tag. */
export function closedTags(html: string): string {
  return html.replace(/<[a-z](?:[^>"]|"[^"]*")*>/gi, (tag) => `${tag.slice(0, -1).replaceAll('>', '&gt;')}>`)
}

/** The text directly inside the element that starts with this tag. */
export function textIn(html: string, tag: string): string {
  return html.slice(html.indexOf(tag) + tag.length).split('<')[0].trim()
}
