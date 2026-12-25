import * as React from 'react'
import type { Monaco } from '@monaco-editor/react'

/**
 * The editor paints its code itself and takes plain hex colours, so classes
 * and custom properties do not reach it. These are read from the page and
 * handed over, and read again when the page changes its theme.
 */
const colourSources = {
  background: 'var(--rfr-diff-viewer-bg,hsl(var(--background)))',
  foreground: 'var(--rfr-diff-viewer-fg,hsl(var(--foreground)))',
  muted: 'var(--rfr-diff-viewer-muted-fg,hsl(var(--muted-foreground)))',
  border: 'var(--rfr-diff-viewer-border,hsl(var(--border)))',
  ring: 'var(--rfr-diff-viewer-ring,hsl(var(--ring)))',
  panel: 'var(--rfr-diff-viewer-sidebar-bg,hsl(var(--sidebar-background,var(--muted))))',
  selection: 'var(--rfr-diff-viewer-selection-bg,hsl(var(--primary)/0.2))',
  added: 'var(--rfr-diff-viewer-added-fg,hsl(var(--success-text,var(--success))))',
  addedLine: 'var(--rfr-diff-viewer-added-bg,hsl(var(--success)/0.12))',
  addedWord: 'var(--rfr-diff-viewer-added-word-bg,hsl(var(--success)/0.16))',
  deleted: 'var(--rfr-diff-viewer-deleted-fg,hsl(var(--destructive-text,var(--destructive))))',
  deletedLine: 'var(--rfr-diff-viewer-deleted-bg,hsl(var(--destructive-text,var(--destructive))/0.08))',
  deletedWord: 'var(--rfr-diff-viewer-deleted-word-bg,hsl(var(--destructive-text,var(--destructive))/0.14))',
  gap: 'var(--rfr-diff-viewer-gap-bg,hsl(var(--muted)))',
  comment: 'var(--rfr-diff-viewer-syntax-comment,hsl(var(--muted-foreground)))',
  keyword: 'var(--rfr-diff-viewer-syntax-keyword,hsl(var(--primary-text,var(--primary))))',
  string: 'var(--rfr-diff-viewer-syntax-string,hsl(var(--success-text,var(--success))))',
  number: 'var(--rfr-diff-viewer-syntax-number,hsl(var(--pending-text,var(--warning))))',
  type: 'var(--rfr-diff-viewer-syntax-type,hsl(var(--info-text,var(--info))))',
  function: 'var(--rfr-diff-viewer-syntax-function,hsl(var(--info-text,var(--info))))',
  punctuation: 'var(--rfr-diff-viewer-syntax-punctuation,hsl(var(--muted-foreground)))',
} as const

const codeFont = {
  fontFamily: 'var(--font-mono, ui-monospace, SFMono-Regular, Menlo, monospace)',
  fontSize: 'var(--rfr-diff-viewer-code-font-size,0.8125rem)',
  lineHeight: 'var(--rfr-diff-viewer-code-line-height,1.25rem)',
}

type Colour = keyof typeof colourSources

export interface EditorLook {
  /** `#rrggbbaa`; a colour the browser could not work out is left out. */
  colours: Partial<Record<Colour, string>>
  dark: boolean
  /** The reader asked for less motion. */
  still: boolean
  fontFamily?: string
  fontSize?: number
  lineHeight?: number
}

const hex = (channels: number[]) => `#${channels.map((c) => Math.round(c).toString(16).padStart(2, '0')).join('')}`

function toHex(css: string): string | undefined {
  const rgb = /^rgba?\(\s*([\d.]+)[,\s]+([\d.]+)[,\s]+([\d.]+)(?:[,\s/]+([\d.]+))?\s*\)$/.exec(css)
  if (rgb) return hex([Number(rgb[1]), Number(rgb[2]), Number(rgb[3]), Number(rgb[4] ?? 1) * 255])
  // Newer colour spaces keep their own notation, so the browser paints one pixel of it.
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 1
  const pen = css ? canvas.getContext('2d') : null
  if (!pen) return undefined
  pen.fillStyle = css
  pen.fillRect(0, 0, 1, 1)
  return hex([...pen.getImageData(0, 0, 1, 1).data])
}

const brightness = (colour: string) => {
  const [r, g, b] = [1, 3, 5].map((at) => parseInt(colour.slice(at, at + 2), 16))
  return (0.299 * r + 0.587 * g + 0.114 * b) / 255
}

const pixels = (css: string) => {
  const size = parseFloat(css)
  return size > 0 ? size : undefined
}

export function readEditorLook(root: HTMLElement): EditorLook {
  const sample = document.createElement('span')
  sample.hidden = true
  Object.assign(sample.style, codeFont)
  root.append(sample)
  const style = getComputedStyle(sample)
  const colours: EditorLook['colours'] = {}
  for (const [name, source] of Object.entries(colourSources)) {
    sample.style.color = source
    const colour = toHex(style.color)
    if (colour) colours[name as Colour] = colour
  }
  const look: EditorLook = {
    colours,
    dark: colours.background ? brightness(colours.background) < 0.5 : false,
    still: window.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false,
    fontFamily: style.fontFamily || undefined,
    fontSize: pixels(style.fontSize),
    lineHeight: pixels(style.lineHeight),
  }
  sample.remove()
  return look
}

/** Which colour each kind of word takes. A name covers what starts with it: `string` covers `string.escape`. */
const words: [token: string, colour: Colour][] = [
  ['', 'foreground'],
  ['comment', 'comment'],
  ['keyword', 'keyword'],
  ['tag', 'keyword'],
  ['metatag', 'keyword'],
  ['string', 'string'],
  ['attribute.value', 'string'],
  ['regexp', 'string'],
  ['number', 'number'],
  ['constant', 'number'],
  ['type', 'type'],
  ['annotation', 'type'],
  ['attribute.name', 'type'],
  ['string.key', 'type'],
  ['predefined', 'function'],
  ['support.function', 'function'],
  ['function', 'function'],
  ['delimiter', 'punctuation'],
  ['operator', 'punctuation'],
]

const surfaces: [name: string, colour: Colour, opacity?: number][] = [
  ['editor.background', 'background'],
  ['editor.foreground', 'foreground'],
  ['editorGutter.background', 'background'],
  ['minimap.background', 'background'],
  ['editorCursor.foreground', 'foreground'],
  ['editorLineNumber.foreground', 'muted'],
  ['editorLineNumber.activeForeground', 'muted'],
  ['editor.selectionBackground', 'selection'],
  ['editorIndentGuide.background1', 'border'],
  ['editorIndentGuide.activeBackground1', 'muted', 0.5],
  ['editorOverviewRuler.border', 'border'],
  ['scrollbar.shadow', 'border', 0],
  ['scrollbarSlider.background', 'muted', 0.14],
  ['scrollbarSlider.hoverBackground', 'muted', 0.28],
  ['scrollbarSlider.activeBackground', 'muted', 0.4],
  ['focusBorder', 'ring'],
  ['editorBracketHighlight.foreground1', 'punctuation'],
  ['editorBracketHighlight.foreground2', 'keyword'],
  ['editorBracketHighlight.foreground3', 'type'],
  ['diffEditor.border', 'border'],
  ['diffEditor.diagonalFill', 'gap'],
  ['diffEditor.insertedLineBackground', 'addedLine'],
  ['diffEditor.insertedTextBackground', 'addedWord'],
  ['diffEditorGutter.insertedLineBackground', 'addedLine'],
  ['diffEditorOverview.insertedForeground', 'added', 0.6],
  ['diffEditor.removedLineBackground', 'deletedLine'],
  ['diffEditor.removedTextBackground', 'deletedWord'],
  ['diffEditorGutter.removedLineBackground', 'deletedLine'],
  ['diffEditorOverview.removedForeground', 'deleted', 0.6],
  ['diffEditor.unchangedRegionBackground', 'panel'],
  ['diffEditor.unchangedRegionForeground', 'muted'],
]

export function defineEditorTheme(monaco: Monaco, name: string, { colours, dark }: EditorLook) {
  const colors: Record<string, string> = {}
  for (const [surface, from, opacity] of surfaces) {
    const colour = colours[from]
    if (colour) colors[surface] = opacity === undefined ? colour : `${colour.slice(0, 7)}${hex([opacity * 255]).slice(1)}`
  }
  monaco.editor.defineTheme(name, {
    base: dark ? 'vs-dark' : 'vs',
    // The editor's own themes have rules that would win over ours for single languages.
    inherit: false,
    rules: words.flatMap(([token, from]) => {
      const colour = colours[from]
      return colour ? [{ token, foreground: colour.slice(1, 7) }] : []
    }),
    colors,
  })
}

/** The look of the editor, kept up to date with the classes, attributes and styles around `root`. */
export function useEditorLook(root: React.RefObject<HTMLElement | null>): EditorLook | null {
  const [look, setLook] = React.useState<EditorLook | null>(null)
  React.useEffect(() => {
    const element = root.current
    if (!element) return
    const read = () => {
      const next = readEditorLook(element)
      setLook((last) => (JSON.stringify(last) === JSON.stringify(next) ? last : next))
    }
    read()
    const observer = new MutationObserver(read)
    for (let node: HTMLElement | null = element; node; node = node.parentElement) {
      observer.observe(node, { attributes: true, attributeFilter: ['class', 'data-theme', 'style'] })
    }
    return () => observer.disconnect()
  }, [root])
  return look
}
