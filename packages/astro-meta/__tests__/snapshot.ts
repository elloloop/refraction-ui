/** An element with all that a browser or a screen reader acts on, and nothing else. */
export interface Snapshot {
  tag: string
  attributes: Record<string, string>
  classes: string[]
  text: string
  children: Snapshot[]
}

/**
 * Writes down the elements in `root`. It is sent to a page as well, so it uses
 * nothing from outside itself. What is not shown is left out: an Astro page
 * holds a closed panel as `hidden` where React has none.
 */
export function snapshot(root: Element): Snapshot[] {
  const references = ['for', 'aria-labelledby', 'aria-describedby', 'aria-controls', 'aria-owns', 'aria-activedescendant', 'aria-errormessage', 'aria-details', 'list', 'popovertarget']
  const squeeze = (text: string | null) => (text ?? '').replace(/\s+/g, ' ').trim()
  const byId = (id: string) => root.ownerDocument.getElementById(id) ?? root.querySelector(`[id="${id}"]`)
  const target = (id: string) => {
    const el = byId(id)
    return el ? `→ ${el.getAttribute('role') ?? el.tagName.toLowerCase()} "${squeeze(el.textContent).slice(0, 24)}"` : '→ nothing'
  }
  const read = (el: Element): Snapshot | null => {
    if (/^(script|style|template|link|astro-island)$/i.test(el.tagName)) return null
    if (el.matches('[hidden], [type=hidden], [style*="display: none"], [style*="display:none"]')) return null
    const attributes: Record<string, string> = {}
    for (const { name, value } of Array.from(el.attributes)) {
      // Hooks of either one's own code, and names either one makes up.
      if (name === 'class' || name === 'id' || name === 'name' || name === 'open' || /^data-(?!state|orientation|disabled|side|align|variant|size)/.test(name)) continue
      if (name === 'value' || name === 'checked' || name === 'selected') continue
      // Says nothing in a page of HTML.
      if (name === 'xmlns') continue
      // The size of a canvas is set by the script that draws on it.
      if (el.tagName.toLowerCase() === 'canvas' && (name === 'width' || name === 'height')) continue
      if (references.includes(name) && value.split(/\s+/).some((id) => byId(id)?.closest('[hidden]'))) continue
      if (references.includes(name)) attributes[name] = value.split(/\s+/).map(target).join(' ')
      else if (name === 'style') {
        // A variable that an element around it sets is as good as its value.
        const { style } = root.ownerDocument.createElement('div')
        style.cssText = value.replace(/var\((--[\w-]+)[^()]*\)/g, (use, variable) => {
          const around = el.closest<HTMLElement>(`[style*="${variable}:"]`)
          return around?.style.getPropertyValue(variable) || use
        })
        for (const property of Array.from(style)) attributes[`style ${property}`] = squeeze(style.getPropertyValue(property))
      } else attributes[name] = value === name || value === '' ? '' : squeeze(value).replace(/url\(#[^)]*\)/g, 'url(#…)')
    }
    if (el.matches('input, textarea, select')) attributes['.value'] = (el as HTMLInputElement).value
    if (el.matches('input[type=checkbox], input[type=radio]')) attributes['.checked'] = String((el as HTMLInputElement).checked)
    // An element with a name of its own is a <div> to a browser, but for its layout, and hands its settings to its script.
    const own = el.tagName.includes('-')
    if (own) for (const name of Object.keys(attributes)) if (!/^(role|aria-|style )/.test(name)) delete attributes[name]
    return {
      tag: own ? 'div' : el.tagName.toLowerCase(),
      attributes,
      classes: [...new Set((el.getAttribute('class') ?? '').split(/\s+/).filter((name) => name && !(own && name === 'block')))].sort(),
      text: squeeze(Array.from(el.childNodes).filter((node) => node.nodeType === 3).map((node) => node.textContent).join(' ')),
      children: Array.from(el.children).map(read).filter((child) => child !== null),
    }
  }
  return Array.from(root.children).map(read).filter((child) => child !== null)
}

const allText = (node: Snapshot): string => [node.text, ...node.children.map(allText)].filter(Boolean).join(' ')
const label = (node: Snapshot): string =>
  `<${node.tag}${node.attributes.role ? ` role=${node.attributes.role}` : ''}>${allText(node) ? ` "${allText(node).slice(0, 30)}"` : ''}`

/** How alike two elements are, to find which belongs to which. */
function likeness(a: Snapshot, b: Snapshot): number {
  if (a.tag !== b.tag && a.attributes.role !== b.attributes.role) return 0
  const shared = a.classes.filter((name) => b.classes.includes(name)).length
  const classes = Math.max(a.classes.length, b.classes.length)
  return (
    (a.tag === b.tag ? 1 : 0.4) +
    (a.attributes.role === b.attributes.role ? 1 : 0) +
    (classes ? shared / classes : 1) +
    (allText(a) === allText(b) ? 1 : 0)
  )
}

/** Pairs up two lists of elements, in order. */
function pairUp(a: Snapshot[], b: Snapshot[]): [Snapshot | undefined, Snapshot | undefined][] {
  const best = Array.from({ length: a.length + 1 }, () => new Array<number>(b.length + 1).fill(0))
  for (let i = a.length - 1; i >= 0; i--)
    for (let j = b.length - 1; j >= 0; j--) {
      const alike = likeness(a[i], b[j])
      best[i][j] = Math.max(best[i + 1][j], best[i][j + 1], alike ? alike + best[i + 1][j + 1] : 0)
    }
  const pairs: [Snapshot | undefined, Snapshot | undefined][] = []
  let i = 0
  let j = 0
  while (i < a.length || j < b.length) {
    const alike = i < a.length && j < b.length ? likeness(a[i], b[j]) : 0
    if (alike && best[i][j] === alike + best[i + 1][j + 1]) pairs.push([a[i++], b[j++]])
    else if (j >= b.length || (i < a.length && best[i][j] === best[i + 1][j])) pairs.push([a[i++], undefined])
    else pairs.push([undefined, b[j++]])
  }
  return pairs
}

/** Every way in which the Astro render is not the React render, in words. */
export function compare(astro: Snapshot[], react: Snapshot[], path = ''): string[] {
  const found: string[] = []
  for (const [a, r] of pairUp(astro, react)) {
    if (!a || !r) {
      found.push(`${path}${label((a ?? r)!)} is only in ${a ? 'Astro' : 'React'}`)
      continue
    }
    const here = `${path}${label(r)}`
    // A class that waits for a part to be shown may stand there before it is.
    const extra = a.classes.filter((name) => !r.classes.includes(name) && !name.startsWith('has-[[data-'))
    // `data-[selected]:bg-accent` of the chosen row is as good as `bg-accent`.
    const missing = r.classes.filter((name) => !a.classes.includes(name) && !a.classes.includes(`data-[selected]:${name}`))
    if (a.tag !== r.tag) found.push(`${here} is a <${a.tag}>`)
    if (missing.length) found.push(`${here} lacks the classes ${missing.join(' ')}`)
    if (extra.length) found.push(`${here} has the extra classes ${extra.join(' ')}`)
    if (a.text !== r.text) found.push(`${here} says "${a.text}", not "${r.text}"`)
    for (const name of new Set([...Object.keys(a.attributes), ...Object.keys(r.attributes)]))
      if (
        a.attributes[name] !== r.attributes[name] &&
        // React may name what it draws later, as it opens.
        !(a.attributes[name] === undefined && r.attributes[name] === '→ nothing') &&
        // The script of an Astro component may keep its state where React has none to show.
        !(/^data-(state|disabled)$/.test(name) && r.attributes[name] === undefined)
      )
        found.push(`${here} has ${name}=${JSON.stringify(a.attributes[name])}, not ${JSON.stringify(r.attributes[name])}`)
    found.push(...compare(a.children, r.children, `${path}${r.tag}${r.attributes.role ? `[${r.attributes.role}]` : ''} > `))
  }
  return found
}
