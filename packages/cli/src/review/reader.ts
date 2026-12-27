import type { Page } from '../browser/page.js'
import { flatten, type Box } from '../browser/tree.js'
import type { Color, Facts, Navigation, Paragraph, Seen, TextOnPage } from './facts.js'

type Measured = Omit<Facts, 'nameless'>

/** Not `option` or `gridcell`: an empty day in a calendar is one, and rightly says nothing. */
const NEEDS_NAME = new Set(['button', 'checkbox', 'combobox', 'link', 'menuitem', 'menuitemcheckbox', 'menuitemradio', 'radio', 'searchbox', 'slider', 'spinbutton', 'switch', 'tab', 'textbox'])

export async function readFacts(page: Page): Promise<Facts> {
  const measured = await page.evaluate<Measured>(`(${measure.toString()})()`)
  if (measured.drawn) return { ...measured, nameless: [] }
  // The browser itself says what a control is called: working that out again would find other answers.
  const nameless = flatten(await page.layout()).flatMap(({ role, name, box }): Seen[] => {
    if (name || !box || box.width <= 1 || box.height <= 1 || !NEEDS_NAME.has(role)) return []
    return [{ element: measured.targets.find((target) => isSameBox(target.box, box))?.element ?? role, box }]
  })
  return { ...measured, nameless }
}

function isSameBox(a: Box, b: Box): boolean {
  return a.x === b.x && a.y === b.y && a.width === b.width && a.height === b.height
}

/**
 * Reads the numbers off the page. It is sent to the browser as text, so it can use nothing from
 * outside itself, and it judges nothing: what is wrong is decided in rules.ts. Where a page does
 * not say something for certain, such as the colour behind text on a photo, it is left out.
 */
function measure(): Measured {
  const HEADING = 'h1, h2, h3, h4, h5, h6, [role="heading"]'
  const MAIN = 'main, [role="main"]'
  const DIALOG = 'dialog, [role="dialog"], [role="alertdialog"]'
  const NAVIGATION = 'nav, [role="navigation"]'
  const BESIDE = `${NAVIGATION}, aside, footer, [role="complementary"], [role="contentinfo"]`
  const REGION = `${MAIN}, ${DIALOG}, ${BESIDE}, form, article, section, header, [role="banner"], [role="region"], [role="search"]`
  const LIST = 'ul, ol, [role="list"]'
  const CHOICE = 'input[type="checkbox"], input[type="radio"], [role="checkbox"], [role="radio"], [role="switch"]'
  const CONTROL = `a[href], button, input:not([type="hidden"]), select, textarea, summary, ${['button', 'link', 'checkbox', 'switch', 'radio', 'tab', 'menuitem', 'menuitemcheckbox', 'menuitemradio', 'option', 'slider', 'combobox'].map((role) => `[role="${role}"]`).join(', ')}`
  const PICTURE = 'img, picture, video, canvas, iframe, object, embed, svg, svg *'
  const NOT_WORDS = 'script, style, noscript, template, svg, [aria-hidden="true"], [inert]'
  /** Lists of links that are not the way between an app's areas. */
  const OTHER_NAVIGATION = /breadcrumb|pagination|contents|on this page/i
  const NAME_LENGTH = 40
  /** Text may reach this far over an edge: letter spacing and rounding do that by themselves. */
  const OVER_THE_EDGE = 2

  type Rect = Pick<DOMRect, 'left' | 'top' | 'right' | 'bottom' | 'width' | 'height'>

  const all = (selector: string, root: ParentNode = document) => Array.from(root.querySelectorAll(selector))
  const rectOf = (element: Element): Rect => element.getBoundingClientRect()
  const boxOf = ({ left, top, width, height }: Rect) => ({ x: Math.round(left) + Math.round(scrollX), y: Math.round(top) + Math.round(scrollY), width: Math.round(width), height: Math.round(height) })
  const around = (rects: Rect[]): Rect => {
    const [left, top] = [Math.min(...rects.map((rect) => rect.left)), Math.min(...rects.map((rect) => rect.top))]
    const [right, bottom] = [Math.max(...rects.map((rect) => rect.right)), Math.max(...rects.map((rect) => rect.bottom))]
    return { left, top, right, bottom, width: right - left, height: bottom - top }
  }

  const styles = new Map<Element, CSSStyleDeclaration>()
  const styleOf = (element: Element) => {
    const style = styles.get(element) ?? getComputedStyle(element)
    styles.set(element, style)
    return style
  }

  // Names

  const oneLine = (text: string | null | undefined) => (text ?? '').replace(/\s+/g, ' ').trim()
  const wordsIn = (element: Element) => oneLine(element instanceof HTMLElement ? element.innerText : element.textContent)
  const nameOf = (element: Element): string => {
    const labelled = element.getAttribute('aria-labelledby')?.split(/\s+/).map((id) => document.getElementById(id)?.textContent).join(' ')
    const given = oneLine(element.getAttribute('aria-label')) || oneLine(labelled)
    if (given) return given
    if (element.matches('input, select, textarea')) {
      const field = element as HTMLInputElement
      const pressed = ['submit', 'button', 'reset'].includes(field.type) ? field.value : ''
      return oneLine(pressed || field.labels?.[0]?.textContent || field.placeholder || field.name)
    }
    return oneLine(element.querySelector(`${HEADING}, caption`)?.textContent) || wordsIn(element)
  }
  const describe = (element: Element, name = nameOf(element)) => {
    const kind = element.getAttribute('role') ?? element.localName
    const letters = Array.from(name)
    if (letters.length) return `${kind} "${letters.length > NAME_LENGTH ? `${letters.slice(0, NAME_LENGTH - 1).join('')}…` : name}"`
    return /^[A-Za-z][\w-]*$/.test(element.id) ? `${kind}#${element.id}` : kind
  }
  const see = (element: Element, name?: string): Seen => ({ element: describe(element, name), box: boxOf(rectOf(element)) })

  // What is seen

  const cuts = (element: Element) => /hidden|clip/.test(`${styleOf(element).overflowX} ${styleOf(element).overflowY}`)
  const isOutOfFlow = (element: Element) => /absolute|fixed/.test(styleOf(element).position)
  /** What an element lies in, from the inside out. One that is out of the flow is not held by all of its parents. */
  const holdersOf = (element: Element): Element[] => {
    const holders: Element[] = []
    let { position } = styleOf(element)
    for (let parent = element.parentElement; parent && parent !== document.body; parent = parent.parentElement) {
      if (position === 'fixed') break
      const style = styleOf(parent)
      if (style.display === 'contents' || (position === 'absolute' && style.position === 'static' && style.transform === 'none')) continue
      holders.push(parent)
      position = style.position
    }
    return holders
  }
  const isOutside = (rect: Rect, holder: Rect) => holder.width <= 1 || holder.height <= 1 || rect.right <= holder.left || rect.left >= holder.right || rect.bottom <= holder.top || rect.top >= holder.bottom
  const isOnPage = (rect: Rect) => rect.width > 1 && rect.height > 1 && rect.right + scrollX > 0 && rect.bottom + scrollY > 0
  const seen = new Map<Element, boolean>()
  const isSeen = (element: Element): boolean => {
    const known = seen.get(element)
    if (known !== undefined) return known
    const rect = rectOf(element)
    const answer = element.checkVisibility({ opacityProperty: true, visibilityProperty: true }) && isOnPage(rect) && !holdersOf(element).some((holder) => cuts(holder) && isOutside(rect, rectOf(holder)))
    seen.set(element, answer)
    return answer
  }
  const isDisabled = (element: Element) => {
    const labelled = element.closest('label')?.control
    return Boolean(element.closest(':disabled, [aria-disabled="true"]') || labelled?.matches(':disabled, [aria-disabled="true"]'))
  }

  // Colours

  const pen = document.createElement('canvas').getContext('2d', { willReadFrequently: true })!
  const colors = new Map<string, Color>()
  const toColor = (css: string): Color => {
    const known = colors.get(css)
    if (known) return known
    const plain = /^rgba?\(([\d.]+), ([\d.]+), ([\d.]+)(?:, ([\d.]+))?\)$/.exec(css)
    let color: Color
    if (plain) color = [Number(plain[1]), Number(plain[2]), Number(plain[3]), Number(plain[4] ?? 1)]
    else {
      // Every other way to write a colour, such as `oklch()`, is one the browser can paint.
      pen.clearRect(0, 0, 1, 1)
      pen.fillStyle = 'transparent'
      pen.fillStyle = css
      pen.fillRect(0, 0, 1, 1)
      const [red, green, blue, alpha] = Array.from(pen.getImageData(0, 0, 1, 1).data)
      color = [red, green, blue, alpha / 255]
    }
    colors.set(css, color)
    return color
  }
  /** The colour a theme gives an element under the first of these names that has one. */
  const themeColor = (element: Element, ...names: string[]): Color | undefined => {
    const value = names.map((name) => styleOf(element).getPropertyValue(name).trim()).find(Boolean)
    // A theme holds either a colour or the numbers for `hsl()`.
    const css = [value, `hsl(${value})`].find((candidate) => value && CSS.supports('color', candidate!))
    return css ? toColor(css) : undefined
  }
  /** Under the pointer a fill is a little see-through, which is still the same fill. */
  const isFilledWith = (element: Element, color: Color | undefined) => {
    const fill = toColor(styleOf(element).backgroundColor)
    return color !== undefined && fill[3] >= 0.85 && [0, 1, 2].every((channel) => Math.abs(fill[channel] - color[channel]) <= 2)
  }
  const isOutlined = (element: Element) => {
    const style = styleOf(element)
    return (['Top', 'Right', 'Bottom', 'Left'] as const).every((side) => parseFloat(style[`border${side}Width`]) > 0 && style[`border${side}Style`] !== 'none' && toColor(style[`border${side}Color`])[3] > 0)
  }
  const isFilled = (element: Element) => toColor(styleOf(element).backgroundColor)[3] > 0 || styleOf(element).backgroundImage !== 'none'
  const isPainted = (element: Element) => isFilled(element) || isOutlined(element)

  /** The fill of one layer, or nothing when it is not one plain colour. */
  const fillOf = (layer: Element): Color | undefined => {
    const style = styleOf(layer)
    if (layer.matches(PICTURE) || style.backgroundImage !== 'none' || style.mixBlendMode !== 'normal' || style.backgroundClip === 'text') return undefined
    const { width, height } = rectOf(layer)
    const isCovered = ['::before', '::after'].some((part) => {
      const drawn = getComputedStyle(layer, part)
      if (/^(none|normal)$/.test(drawn.content) || (drawn.backgroundImage === 'none' && toColor(drawn.backgroundColor)[3] === 0)) return false
      return parseFloat(drawn.width) > width / 2 && parseFloat(drawn.height) > height / 2
    })
    return isCovered ? undefined : toColor(style.backgroundColor)
  }
  /** What lies under an element, itself first, or nothing when another thing lies over it. */
  const layersUnder = (element: Element, x: number, y: number): Element[] | undefined => {
    const stack = document.elementsFromPoint(x, y)
    const at = stack.indexOf(element)
    if (at >= 0) return stack.slice(0, at).some((above) => !element.contains(above) && !above.contains(element) && (isPainted(above) || above.matches(PICTURE))) ? undefined : stack.slice(at)
    // Outside the window the browser does not say, so what it is written in has to do.
    const layers: Element[] = []
    for (let layer: Element | null = element; layer; layer = layer.parentElement) {
      layers.push(layer)
      if (toColor(styleOf(layer).backgroundColor)[3] === 1) return layers
      if (isOutOfFlow(layer)) return undefined
    }
    return layers
  }
  const scheme = styleOf(document.documentElement).colorScheme
  const isDarkCanvas = /dark/.test(scheme) && (!/light/.test(scheme) || matchMedia('(prefers-color-scheme: dark)').matches)
  const colorsBehind = (element: Element, { left, top, width, height }: Rect): Color[] | undefined => {
    const behind: Color[] = []
    const layers = layersUnder(element, left + width / 2, top + height / 2)
    for (const layer of layers ?? []) {
      const fill = fillOf(layer)
      if (!fill) return undefined
      if (fill[3] > 0) behind.push(fill)
      if (fill[3] === 1) return behind
    }
    return !layers || isDarkCanvas ? undefined : [...behind, [255, 255, 255, 1]]
  }
  /** Opacity that covers a fill as well as the text changes both, and then the text alone does not tell. */
  const inkOf = (element: Element, css: string): Color | undefined => {
    let opacity = 1
    let hasFill = false
    for (let part: Element | null = element; part; part = part.parentElement) {
      const style = styleOf(part)
      hasFill ||= isFilled(part)
      if ((Number(style.opacity) < 1 && hasFill) || !/^(none|drop-shadow.*)$/.test(style.filter)) return undefined
      opacity *= Number(style.opacity)
    }
    const [red, green, blue, alpha] = toColor(css)
    return alpha * opacity > 0 ? [red, green, blue, alpha * opacity] : undefined
  }

  // Text

  const blockOf = (element: Element): Element => {
    let block = element
    while (/^(inline|contents)$/.test(styleOf(block).display) && block.parentElement) block = block.parentElement
    return block
  }
  const overflowOf = (element: Element, rect: Rect): TextOnPage['overflow'] => {
    const own = rectOf(blockOf(element))
    for (const holder of [element, ...holdersOf(element)]) {
      const style = styleOf(holder)
      if (style.display === 'inline') continue
      if (style.transform !== 'none' || /auto|scroll/.test(style.overflowX) || style.textOverflow === 'ellipsis' || style.webkitLineClamp !== 'none') return undefined
      const edge = rectOf(holder)
      const by = Math.round(Math.max(rect.right - edge.right, edge.left - rect.left))
      const isCut = /hidden|clip/.test(style.overflowX)
      if (by > OVER_THE_EDGE && (isCut || isPainted(holder))) {
        // A whole slide or column that reaches past the edge is waiting there to be moved in.
        const isWaiting = isCut && (own.right > edge.right + OVER_THE_EDGE || own.left < edge.left - OVER_THE_EDGE)
        return isWaiting ? undefined : { by, of: describe(holder), cut: isCut }
      }
      if (isPainted(holder) || isOutOfFlow(holder)) return undefined
    }
    return undefined
  }

  const texts: TextOnPage[] = []
  const blocks = new Map<Element, { characters: number; lines: Rect[] }>()
  const addText = (element: Element, words: string, rects: Rect[], css: string) => {
    const rect = around(rects)
    const style = styleOf(element)
    const color = isDisabled(element) ? undefined : inkOf(element, css)
    const behind = color && colorsBehind(element, rects[0])
    const overflow = element.matches('input, select, textarea') ? undefined : overflowOf(element, rect)
    texts.push({ element: describe(element, words), box: boxOf(rect), characters: words.length, size: parseFloat(style.fontSize), weight: Number(style.fontWeight), ...(color && behind ? { paint: { color, behind } } : {}), ...(overflow ? { overflow } : {}) })
  }
  const readTexts = () => {
    const parts = new Map<Element, { words: string[]; rects: Rect[] }>()
    const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT)
    const range = document.createRange()
    while (walker.nextNode()) {
      const node = walker.currentNode
      const parent = node.parentElement
      if (!parent || !oneLine(node.textContent) || parent.closest(NOT_WORDS) || !isSeen(parent)) continue
      range.selectNodeContents(node)
      const rects = Array.from(range.getClientRects()).filter(isOnPage)
      if (!rects.length) continue
      const part = parts.get(parent) ?? { words: [], rects: [] }
      part.words.push(oneLine(node.textContent))
      part.rects.push(...rects)
      parts.set(parent, part)
      if (parent.closest('pre, [contenteditable="true"], [role="textbox"]')) continue
      const block = blocks.get(blockOf(parent)) ?? { characters: 0, lines: [] }
      block.characters += oneLine(node.textContent).length
      block.lines.push(...rects)
      blocks.set(blockOf(parent), block)
    }
    for (const [element, { words, rects }] of parts) {
      const text = words.join(' ')
      // A lone dot, dash or emoji is a drawing more than it is something to read.
      if (/[\p{L}\p{N}]/u.test(text)) addText(element, text, rects, styleOf(element).webkitTextFillColor)
    }
    for (const field of all('input, select, textarea') as HTMLInputElement[]) {
      if (/^(checkbox|radio|range|color|file|hidden|image)$/.test(field.type) || field.closest(NOT_WORDS) || !isSeen(field)) continue
      const words = oneLine(field instanceof HTMLSelectElement ? field.selectedOptions[0]?.text : field.value)
      if (words) addText(field, words, [rectOf(field)], styleOf(field).color)
      else if (field.placeholder) addText(field, oneLine(field.placeholder), [rectOf(field)], getComputedStyle(field, '::placeholder').color)
    }
  }
  const readParagraphs = (): Paragraph[] =>
    Array.from(blocks).flatMap(([element, { characters, lines: rects }]): Paragraph[] => {
      const lines: { middle: number; width: number }[] = []
      for (const { top, height, width } of rects) {
        const middle = top + height / 2
        const same = lines.find((line) => Math.abs(line.middle - middle) < height / 2)
        if (same) same.width += width
        else lines.push({ middle, width })
      }
      if (lines.length < 2) return []
      const widths = lines.map((line) => line.width)
      const total = widths.reduce((sum, width) => sum + width, 0)
      return [{ ...see(element, wordsIn(element)), longestLine: Math.round((characters * Math.max(...widths)) / total) }]
    })

  // Arrangement

  const isCard = (element: Element): boolean => {
    if (element.getAttribute('data-slot') === 'card') return true
    if (!element.matches('div, section, article, li') || element.getAttribute('role') || isOutOfFlow(element)) return false
    const { width, height } = rectOf(element)
    const style = styleOf(element)
    if (width < 96 || height < 48 || parseFloat(style.borderTopLeftRadius) === 0 || !(isOutlined(element) || style.boxShadow !== 'none')) return false
    if (style.borderTopStyle === 'dashed' || !isFilledWith(element, themeColor(element, '--rfr-card-bg', '--card'))) return false
    // The frame of a field or of a table looks the same and is not one.
    const isFrame = element.querySelector(':scope > table, :scope > pre') || (element.querySelector('input, select, textarea, [contenteditable="true"]') && !element.querySelector(HEADING))
    return !isFrame && wordsIn(element) !== ''
  }
  const readCards = (): Facts['cards'] => {
    const cards = all('[data-slot="card"], div, section, article, li').filter((element) => isSeen(element) && isCard(element))
    return cards.map((card) => {
      const outer = cards.filter((other) => other !== card && other.contains(card)).at(-1)
      return { ...see(card), inside: outer ? cards.indexOf(outer) : -1 }
    })
  }

  const readMainActions = (): Facts['mainActions'] => {
    const regions: Element[] = []
    return all('button, a[href], input[type="submit"], input[type="button"], [role="button"]').flatMap((element) => {
      const isChosen = element.matches('[aria-pressed="true"], [aria-current]:not([aria-current="false"]), [aria-selected="true"], [aria-checked="true"]')
      const role = element.getAttribute('role')
      // An event in a calendar has the main colour too. It lies where its time is, not in the flow like a button.
      if (isChosen || styleOf(element).position === 'absolute' || (role && role !== 'button' && role !== 'link') || !isSeen(element) || isDisabled(element) || !isFilledWith(element, themeColor(element, '--rfr-button-bg', '--primary'))) return []
      let region = element.parentElement!
      while (region !== document.body && !region.matches(REGION) && !isCard(region)) region = region.parentElement!
      if (!regions.includes(region)) regions.push(region)
      return [{ ...see(element), region: regions.indexOf(region), regionName: region === document.body ? 'the page' : describe(region) }]
    })
  }

  const isTitle = (element: Element | null, item: Element) => {
    if (!element || element.querySelector(CONTROL) || element.matches(CONTROL) || !wordsIn(element)) return false
    return element.matches(HEADING) || /label|title|heading/.test(element.getAttribute('data-slot') ?? '') || parseFloat(styleOf(element).fontSize) < parseFloat(styleOf(item).fontSize)
  }
  const readNavigation = (element: Element): Navigation => {
    const lists = new Map<Element, Element[]>()
    for (const item of all('a[href], button', element)) {
      if (!isSeen(item) || item.matches('[aria-haspopup], [aria-expanded]')) continue
      const list = item.closest(LIST)
      const holder = list && element.contains(list) ? list : item.parentElement!
      lists.set(holder, [...(lists.get(holder) ?? []), item])
    }
    const written = Array.from(lists).filter(([holder]) => holder.matches(LIST))
    // Without a list, only the longest run is sure to be destinations and not a logo or an account.
    const longest = Array.from(lists).sort(([, a], [, b]) => b.length - a.length).slice(0, 1)
    const destinations = (written.length ? written : longest).flatMap(([holder, items]) => {
      const isInside = element.contains(holder.parentElement!.closest('li, details, [role="group"]'))
      const isTitled = holder.matches('[aria-label], [aria-labelledby]') || [holder, holder.parentElement!].some((part) => part !== element && isTitle(part.previousElementSibling, items[0]))
      return items.map((item) => ({ item, grouped: isInside || isTitled }))
    })
    const rects = destinations.map(({ item }) => rectOf(item))
    const isColumn = rects.length > 2 && rects.every((rect, index) => index === 0 || rect.top >= rects[index - 1].bottom - 1)
    const isDocked = rects.length > 2 && [element, ...holdersOf(element)].some((part) => styleOf(part).position === 'fixed') && rects.every((rect) => rect.top > innerHeight / 2)
    return {
      ...see(element, oneLine(element.getAttribute('aria-label'))),
      destinations: destinations.map(({ item, grouped }) => ({ name: nameOf(item), ...(item instanceof HTMLAnchorElement ? { href: item.href } : {}), grouped })),
      marksCurrent: element.querySelector('[aria-current]:not([aria-current="false"])') !== null,
      ofApp: isColumn || isDocked,
    }
  }
  const readNavigations = () =>
    all(NAVIGATION)
      .filter((element) => isSeen(element) && !element.parentElement!.closest(`${NAVIGATION}, ${MAIN}, article, footer, [role="contentinfo"]`) && !OTHER_NAVIGATION.test(element.getAttribute('aria-label') ?? ''))
      .map(readNavigation)

  const readRows = (everything: Element[]): Seen[][] => {
    const isBoxed = (element: Element) => {
      if (element.matches('input:not([type="submit"], [type="button"], [type="reset"])')) return !/^(checkbox|radio|range|color|file|image)$/.test((element as HTMLInputElement).type) && isPainted(element)
      const role = element.getAttribute('role')
      return element.matches('button, a[href], input, select, [role="button"], [role="combobox"]') && (!role || /^(button|link|combobox)$/.test(role)) && isPainted(element)
    }
    return everything.flatMap((parent): Seen[][] => {
      const style = styleOf(parent)
      // Buttons inside the frame of a field are smaller than it on purpose.
      if (!/^(inline-)?flex$/.test(style.display) || !style.flexDirection.startsWith('row') || isOutlined(parent) || !isSeen(parent)) return []
      const controls = Array.from(parent.children).flatMap((child) => {
        const inside = child.matches(CONTROL) ? [child] : all(CONTROL, child)
        return inside.length === 1 && !isOutOfFlow(child) && !isOutOfFlow(inside[0]) && isSeen(inside[0]) && isBoxed(inside[0]) ? inside : []
      })
      // A row that wraps is several rows.
      const rows: Element[][] = []
      for (const control of controls) {
        const { top, bottom, height } = rectOf(control)
        const row = rows.find(([first]) => {
          const other = rectOf(first)
          return Math.min(bottom, other.bottom) - Math.max(top, other.top) > Math.min(height, other.height) / 2
        })
        if (row) row.push(control)
        else rows.push([control])
      }
      return rows.filter((row) => row.length > 1).map((row) => row.map((control) => see(control)))
    })
  }

  const readTargets = (): Facts['targets'] =>
    all(CONTROL).flatMap((element) => {
      if (element.closest('[aria-hidden="true"], [inert]') || isDisabled(element) || pressedThrough.has(element)) return []
      const labels = element.matches(CHOICE) ? Array.from((element as HTMLInputElement).labels ?? []).filter(isSeen) : []
      if (!isSeen(element) && !labels.length) return []
      const own = rectOf(element)
      // A small button can answer to more than is drawn, through a part that nobody sees.
      const wider = ['::before', '::after'].flatMap((part): Rect[] => {
        const drawn = getComputedStyle(element, part)
        if (/^(none|normal)$/.test(drawn.content) || drawn.position !== 'absolute') return []
        const [width, height] = [parseFloat(drawn.width) || 0, parseFloat(drawn.height) || 0]
        const [left, top] = [own.left + (own.width - width) / 2, own.top + (own.height - height) / 2]
        return [{ left, top, width, height, right: left + width, bottom: top + height }]
      })
      const isInline = styleOf(element).display === 'inline'
      // The box of an inline link is as high as its letters, also when it holds a larger icon.
      // A part laid over a button can also be there only to make it easier to press.
      const parts = Array.from(element.children).filter((part) => isInline || isOutOfFlow(part)).map(rectOf).filter(isOnPage)
      const inSentence = isInline && /\p{L}/u.test(wordsIn(blockOf(element)).replace(wordsIn(element), ''))
      // The border of a field can be drawn by the frame around it.
      const frame = element.parentElement!
      const frames = element.matches('input, textarea') && !isOutlined(element) && isOutlined(frame) && rectOf(frame).height - own.height <= 4 ? [rectOf(frame)] : []
      return [{ ...see(element), area: boxOf(around([...(isSeen(element) ? [own, ...wider, ...parts, ...frames] : []), ...labels.map(rectOf)])), inSentence }]
    })

  const readSideways = (everything: Element[]): Facts['sideways'] => {
    const root = document.documentElement
    const scrolls = (element: Element) => /auto|scroll/.test(styleOf(element).overflowX)
    const isFixedInPlace = [root, document.body].some((element) => /hidden|clip/.test(styleOf(element).overflowX))
    // In an app the window often stands still, and the part with the main heading scrolls.
    const anchor = all('h1').find(isSeen) ?? all(MAIN).find(isSeen)
    const inner = anchor ? [anchor, ...holdersOf(anchor)].filter(scrolls) : []
    return [...(isFixedInPlace ? [] : [root]), ...inner].flatMap((scroller) => {
      const { clientWidth: width, scrollWidth: content } = scroller
      if (content <= width + 1) return []
      const edge = scroller === root ? width - scrollX : rectOf(scroller).left + scroller.clientLeft + width - scroller.scrollLeft
      let widest: Element | undefined
      let reach = edge + 1
      for (const element of everything) {
        const { right } = rectOf(element)
        if (right <= reach + 0.5 || (scroller !== root && !scroller.contains(element)) || !isSeen(element)) continue
        const holders = holdersOf(element)
        const until = holders.indexOf(scroller)
        if (holders.slice(0, until < 0 ? undefined : until).some((holder) => styleOf(holder).overflowX !== 'visible')) continue
        widest = element
        reach = right
      }
      return [{ ...(scroller === root ? page : see(scroller)), width, content, ...(widest ? { widest: see(widest) } : {}) }]
    })
  }

  const readHeadings = (): Facts['headings'] => {
    const hasMain = document.querySelector(MAIN) !== null
    return all(HEADING)
      // One that only a screen reader finds counts too, so it need not be seen.
      .filter((element) => element.checkVisibility({ visibilityProperty: true }) && !/^(none|presentation)$/.test(element.getAttribute('role') ?? ''))
      .map((element) => {
        const isFrame = element.closest(BESIDE) || !(hasMain ? element.closest(MAIN) : !element.closest('header, [role="banner"]'))
        return { ...see(element), level: Number(element.getAttribute('aria-level') ?? element.localName.slice(1)) || 2, place: element.closest(DIALOG) ? 'dialog' : isFrame ? 'frame' : 'content' }
      })
  }

  const readTables = (): Facts['tables'] =>
    all('table, [role="table"]')
      .filter((table) => isSeen(table) && !/^(none|presentation|grid)$/.test(table.getAttribute('role') ?? '') && !table.closest('pre, code') && !table.querySelector('pre, table'))
      .map((table) => {
        const rows = all('tr, [role="row"]', table)
        const columns = Math.max(0, ...rows.map((row) => row.querySelectorAll('td, th, [role="cell"], [role="columnheader"], [role="rowheader"]').length))
        return { ...see(table), rows: rows.length, columns, headers: all('th, [role="columnheader"], [role="rowheader"]', table).length }
      })

  /** Dialogs that hold the page back, and how many layers lie over it: a date picker is a dialog too, but dims nothing. */
  const readDialogs = (everything: Element[]): Pick<Facts, 'dialogs' | 'dimmed'> => {
    const dialogs = all(DIALOG).filter((element) => isSeen(element) && element.matches(':modal, [aria-modal="true"]'))
    const layers = everything.filter((element) => {
      const alpha = toColor(styleOf(element).backgroundColor)[3]
      if (styleOf(element).position !== 'fixed' || alpha === 0 || alpha === 1 || element.matches(':modal')) return false
      const { width, height } = rectOf(element)
      return width >= innerWidth - 1 && height >= innerHeight - 1 && isSeen(element)
    })
    return { dialogs: dialogs.map((element) => see(element)), dimmed: layers.length + dialogs.filter((element) => element.matches(':modal')).length }
  }

  const page: Seen = { element: 'the page', box: boxOf(rectOf(document.documentElement)) }
  const touch = matchMedia('(pointer: coarse)').matches
  const nothing: Measured = { url: location.href, page, touch, drawn: true, sideways: [], mains: [], headings: [], mainActions: [], navigations: [], cards: [], texts, paragraphs: [], rows: [], targets: [], dialogs: [], dimmed: 0, tables: [] }
  if (document.querySelector('flutter-view, flt-glass-pane')) return nothing

  // A press on one of these goes to what lies around it.
  const pressedThrough = new Set(all(CONTROL).filter((element) => getComputedStyle(element).pointerEvents === 'none'))
  // What ignores the pointer is left out when the browser is asked what lies at a point.
  const reachable = new CSSStyleSheet()
  reachable.replaceSync('* { pointer-events: auto !important }')
  const before = Array.from(document.adoptedStyleSheets)
  document.adoptedStyleSheets = [...before, reachable]
  try {
    const everything = all('*', document.body)
    readTexts()
    return {
      url: location.href,
      page,
      touch,
      drawn: false,
      sideways: readSideways(everything),
      mains: all(MAIN).filter((element) => element.checkVisibility()).map((element) => see(element)),
      headings: readHeadings(),
      mainActions: readMainActions(),
      navigations: readNavigations(),
      cards: readCards(),
      texts,
      paragraphs: readParagraphs(),
      rows: readRows(everything),
      targets: readTargets(),
      ...readDialogs(everything),
      tables: readTables(),
    }
  } finally {
    document.adoptedStyleSheets = before
  }
}
