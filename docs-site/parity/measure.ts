/** What is painted on the page: boxes, lines of text and icons, with the numbers a person would compare. */
export interface Painted {
  kind: 'box' | 'text' | 'icon'
  x: number
  y: number
  w: number
  h: number
  text?: string
  size?: number
  weight?: number
  color?: Colour
  fill?: Colour
  border?: Colour
  borderWidth?: number
  radius?: number
  shadow?: boolean
}
/** Red, green, blue from 0 to 255 and how solid it is from 0 to 1. */
export type Colour = [number, number, number, number]

const canvas = document.createElement('canvas')
canvas.width = canvas.height = 1
const pen = canvas.getContext('2d', { willReadFrequently: true })!

function colour(css: string, opacity: number): Colour | undefined {
  // A canvas keeps see-through colours less exactly than the browser draws them.
  const written = /^rgba?\(([\d.]+), ([\d.]+), ([\d.]+)(?:, ([\d.]+))?\)$/.exec(css)
  if (written) {
    const solid = Math.round(Number(written[4] ?? 1) * opacity * 100) / 100
    if (solid < 0.01) return undefined
    return [Math.round(+written[1]), Math.round(+written[2]), Math.round(+written[3]), solid]
  }
  pen.clearRect(0, 0, 1, 1)
  pen.fillStyle = '#000'
  pen.fillStyle = css
  pen.fillRect(0, 0, 1, 1)
  const [r, g, b, a] = pen.getImageData(0, 0, 1, 1).data
  const alpha = Math.round((a / 255) * opacity * 100) / 100
  return alpha < 0.01 ? undefined : [r, g, b, alpha]
}

function widthOf(text: string, style: CSSStyleDeclaration) {
  pen.font = `${style.fontWeight} ${style.fontSize} ${style.fontFamily}`
  return pen.measureText(text).width
}

const pixels = (length: string) => parseFloat(length) || 0

/** What ::before and ::after paint where they are placed by hand: bands, bars and dots. */
function pseudoBoxes(element: Element, rect: DOMRect, own: CSSStyleDeclaration, opacity: number): Painted[] {
  return ['::before', '::after'].flatMap((pseudo) => {
    const style = getComputedStyle(element, pseudo)
    if (style.content === 'none' || style.position !== 'absolute') return []
    const [w, h] = [pixels(style.width), pixels(style.height)]
    const seen = opacity * Number(style.opacity)
    const [fill, border] = [colour(style.backgroundColor, seen), pixels(style.borderTopWidth) ? colour(style.borderTopColor, seen) : undefined]
    if (w < 1 || h < 1 || !(fill || border)) return []
    return {
      kind: 'box' as const,
      x: rect.x + pixels(own.borderLeftWidth) + pixels(style.left),
      y: rect.y + pixels(own.borderTopWidth) + pixels(style.top),
      w,
      h,
      fill,
      border,
      borderWidth: border ? pixels(style.borderTopWidth) : 0,
      radius: Math.min(pixels(style.borderTopLeftRadius), w / 2, h / 2),
      shadow: false,
    }
  })
}

const isHidden = (element: Element, style: CSSStyleDeclaration) =>
  style.display === 'none' || style.visibility === 'hidden' || element.closest('.sr-only') !== null

function opacityOf(element: Element) {
  let opacity = 1
  for (let at: Element | null = element; at; at = at.parentElement) opacity *= Number(getComputedStyle(at).opacity)
  return opacity
}

export function measure(): Painted[] {
  const painted: Painted[] = []
  for (const element of document.body.querySelectorAll('*')) {
    const style = getComputedStyle(element)
    const rect = element.getBoundingClientRect()
    if (isHidden(element, style) || rect.width < 1 || rect.height < 1) continue
    const opacity = opacityOf(element)
    if (opacity < 0.01) continue
    const at = { x: rect.x, y: rect.y, w: rect.width, h: rect.height }

    if (element instanceof SVGElement) {
      if (element instanceof SVGSVGElement && !element.parentElement?.closest('svg'))
        painted.push({ kind: 'icon', ...at, color: colour(style.color, opacity) })
      continue
    }

    const fill = colour(style.backgroundColor, opacity)
    const sides = (['Top', 'Right', 'Bottom', 'Left'] as const).filter(
      (side) => parseFloat(style[`border${side}Width`]) > 0 && style[`border${side}Style`] !== 'none',
    )
    const border = sides.length ? colour(style[`border${sides[0]}Color`], opacity) : undefined
    const shadow = /rgba?\([^)]*\) .*[1-9]/.test(style.boxShadow.replace(/rgba\(0, 0, 0, 0\)[^,]*(,|$)/g, ''))
    const radius = Math.min(parseFloat(style.borderTopLeftRadius) || 0, rect.width / 2, rect.height / 2)
    if (fill || border || shadow || style.backgroundImage !== 'none')
      painted.push({
        kind: 'box',
        ...at,
        fill,
        border,
        borderWidth: border ? parseFloat(style[`border${sides[0]}Width`]) : 0,
        radius,
        shadow,
      })

    painted.push(...pseudoBoxes(element, rect, style, opacity))

    const outline = parseFloat(style.outlineWidth)
    if (style.outlineStyle !== 'none' && outline > 0) {
      const out = outline + parseFloat(style.outlineOffset)
      painted.push({
        kind: 'box',
        x: rect.x - out,
        y: rect.y - out,
        w: rect.width + 2 * out,
        h: rect.height + 2 * out,
        border: colour(style.outlineColor, opacity),
        borderWidth: outline,
        radius: radius ? radius + out : 0,
        shadow: false,
      })
    }

    const type = { size: parseFloat(style.fontSize), weight: Number(style.fontWeight), color: colour(style.webkitTextFillColor, opacity) }
    if (element instanceof HTMLInputElement || element instanceof HTMLTextAreaElement) {
      const text = element.value || element.placeholder
      const typed = element.value ? type.color : colour(getComputedStyle(element, '::placeholder').color, opacity)
      const left = parseFloat(style.paddingLeft) + parseFloat(style.borderLeftWidth)
      if (text && !['checkbox', 'radio', 'range', 'file'].includes(element.type))
        painted.push({
          kind: 'text',
          ...at,
          x: rect.x + left,
          w: element.value
            ? rect.width - left - parseFloat(style.paddingRight) - parseFloat(style.borderRightWidth)
            : widthOf(text, style),
          text: element.type === 'password' && element.value ? '•'.repeat(element.value.length) : text,
          ...type,
          color: typed,
        })
      continue
    }
    for (const node of element.childNodes) {
      const text = node.nodeType === Node.TEXT_NODE ? node.textContent!.replace(/\s+/g, ' ').trim() : ''
      if (!text || !type.color) continue
      const range = document.createRange()
      range.selectNodeContents(node)
      const lines = range.getBoundingClientRect()
      if (lines.width > 0) painted.push({ kind: 'text', x: lines.x, y: lines.y, w: lines.width, h: lines.height, text, ...type })
    }
  }
  return painted
}
