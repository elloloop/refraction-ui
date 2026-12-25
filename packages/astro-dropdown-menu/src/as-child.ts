/** `<rfr-as-child …>` around the one element that takes its place. */
const AS_CHILD = /<rfr-as-child((?:[^>"]|"[^"]*")*)>(?:\s|<!--(?:(?!-->)[\s\S])*-->)*<([a-z][\w-]*)((?:[^>"]|"[^"]*")*)/g

/** What is given to the trigger wins; the classes and the style of both stay. */
function merge(given: string, own: string): string {
  let merged = given
  for (const [, name, value] of own.matchAll(/\s([^\s="/]+)(?:="([^"]*)")?/g)) {
    const isGiven = new RegExp(`\\s${name}(?==|\\s|$)`).test(merged)
    if (!isGiven) merged += value === undefined ? ` ${name}` : ` ${name}="${value}"`
    else if (name === 'class') merged = merged.replace(' class="', () => ` class="${value} `)
    else if (name === 'style') merged = merged.replace(' style="', () => ` style="${value};`)
  }
  return merged
}

/** A trigger that is its child: the element inside gets what the trigger would have. */
export function takeChildren(html: string): string {
  return html
    .replace(AS_CHILD, (_, given: string, tag: string, own: string) => `<${tag}${merge(given, own)}`)
    .replaceAll('</rfr-as-child>', '')
}
