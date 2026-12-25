import { readFileSync } from 'node:fs'
import { posix } from 'node:path'
import { createElement, Fragment, isValidElement, type ComponentType, type ReactElement, type ReactNode } from 'react'
import { renderToStaticMarkup } from 'react-dom/server'
import { Fragment as AstroFragment, jsx } from 'astro/jsx-runtime'
import { createComponent, render, renderJSX } from 'astro/runtime/server/index.js'

/** One adapter in both frameworks: what `react-<slug>` and `astro-<slug>` export. */
export interface Twin {
  slug: string
  react?: Record<string, unknown>
  astro: Record<string, unknown>
}

type Props = Record<string, unknown>

/**
 * The adapters that these files draw with, in the helpers they import from
 * beside them too. `read` gives the source of a file, or nothing for none.
 */
export function adaptersIn(files: string[], read: (file: string) => string | undefined): Set<string> {
  const found = new Set<string>()
  const left = [...files]
  // Grows while it is walked, by the files that each one imports.
  for (const seen = new Set<string>(); left.length; ) {
    const file = left.pop()!
    const source = seen.has(file) ? undefined : read(file)
    seen.add(file)
    for (const [, name] of source?.matchAll(/@refraction-ui\/(?:react|astro)-([\w-]+)/g) ?? []) found.add(name)
    for (const [, path] of source?.matchAll(/ from '(\.[^']*)'/g) ?? [])
      left.push(...['.ts', '.tsx'].map((ending) => posix.join(posix.dirname(file), path + ending)))
  }
  return found
}

const holdsMarkup = (value: unknown): boolean =>
  isValidElement(value) || (Array.isArray(value) && value.some((item) => holdsMarkup(item)))

/** The attributes React writes for these props: `strokeWidth` is `stroke-width`, `htmlFor` is `for`. */
function hostAttributes(tag: string, props: Props): Props {
  const { children: _children, dangerouslySetInnerHTML: _markup, ...plain } = props
  const element = createElement(tag, plain)
  // Only the names of SVG have capitals, and React wants those inside of one.
  const page = renderToStaticMarkup(/[A-Z]/.test(tag) ? createElement('svg', null, element) : element)
  const markup = page.slice(page.indexOf(`<${tag}`)).split('>')[0]
  const text = (value: string) =>
    value.replace(/&quot;/g, '"').replace(/&#x27;/g, "'").replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&')
  return Object.fromEntries([...markup.matchAll(/ ([^\s=]+)="([^"]*)"/g)].map(([, name, value]) => [name, text(value)]))
}

/** The names of the props an Astro component takes itself; it writes any other on its element. */
export function takenBy(component: { moduleId?: string }): Set<string> {
  const source = component.moduleId ? readFileSync(component.moduleId, 'utf8') : ''
  const names = /const \{([\s\S]*?)\} = Astro\.props/.exec(source)?.[1] ?? ''
  return new Set([...names.replace(/\/\/.*|\/\*[\s\S]*?\*\//g, '').matchAll(/(?:^|,)\s*['"]?([\w-]+)/g)].map((match) => match[1]))
}

/** The name a prop of React has in Astro: as in HTML, `value` is what a field starts with and `class` its classes. */
function astroName(key: string, value: unknown, taken: Set<string>): string {
  const html = /^default[A-Z]/.test(key) ? key[7].toLowerCase() + key.slice(8) : key.replace(/ClassName$/, 'Class')
  const known = [key, html, html.toLowerCase()].find((name) => taken.has(name))
  if (known) return known
  return typeof value === 'object' ? html : (Object.keys(hostAttributes('input', { [key]: value ?? 0 }))[0] ?? html)
}

let helpers = 0

/** What a helper of the example draws. It is called while React renders, as it may use hooks. */
function drawnBy(type: (props: Props) => ReactNode, props: Props): ReactNode {
  let drawn: ReactNode
  const Capture = () => {
    drawn = type(props)
    return null
  }
  // Each one is a page of its own to React, and the ids it makes up would be the same on all of them.
  renderToStaticMarkup(createElement(Capture), { identifierPrefix: `helper-${++helpers}-` })
  return drawn
}

export type Seen = (name: string, component: { moduleId?: string }, props: Props) => Props

/** The name a React package gives to a component, a member such as `AppShell.Header` included. */
function nameIn(react: Record<string, unknown> = {}, type: unknown): string | undefined {
  for (const [name, value] of Object.entries(react)) {
    if (value === type) return name
    const member = value && /object|function/.test(typeof value) && Object.entries(value).find(([, part]) => part === type)
    if (Array.isArray(member) && /^[A-Z]/.test(member[0])) return name + member[0]
  }
}

/**
 * Turns an example written for React into the same example for Astro: each
 * component becomes the Astro one of the same package and name, `className`
 * becomes `class`, a prop that holds markup becomes the slot of that name,
 * markup inside data, or that a function gives, becomes a component, and event
 * handlers and the keys of rows go, since an Astro page has neither. `seen` is
 * told each component that is put on the page, as `<slug>/<Component>`, and
 * gives the props it gets there.
 */
export function toAstro(node: ReactNode, twins: Twin[], seen: Seen = (_name, _component, props) => props): unknown {
  if (Array.isArray(node)) return node.map((item) => toAstro(item, twins, seen))
  if (!isValidElement(node)) return typeof node === 'boolean' ? null : node
  const { type, props } = node as ReactElement<Props>
  // With `asChild` the two are one element, so only the outer one is told of.
  const inside = () => toAstro(props.children as ReactNode, twins, props.asChild ? undefined : seen)

  if (type === Fragment) return jsx(AstroFragment, { children: inside() })
  const own = props.dangerouslySetInnerHTML as { __html: string } | undefined
  if (typeof type === 'string')
    return jsx(type, { ...hostAttributes(type, props), ...(own ? { 'set:html': own.__html } : { children: inside() }) })

  const only = (type as { astroName?: string }).astroName
  for (const { slug, react, astro } of twins) {
    const name = only && only in astro ? only : nameIn(react, type)
    if (!name) continue
    if (!astro[name]) throw new Error(`astro-${slug} has no ${name}`)
    const out: Props = props.children === undefined ? {} : { children: inside() }
    const taken = takenBy(astro[name] as object)
    for (const [key, value] of Object.entries(props)) {
      if (key === 'children' || (typeof value === 'function' && /^on[A-Z]|^get\w*Key$/.test(key))) continue
      if (key === 'className') out.class = value
      else if (holdsMarkup(value)) out[key] = Object.assign(jsx(AstroFragment, { children: toAstro(value as ReactNode, twins, seen) }), { $$slot: true })
      else if (typeof value === 'function' && /Props$/.test(key)) out[key] = (...given: unknown[]) => hostAttributes('div', value(...given))
      else out[astroName(key, value, taken)] = inData(value, twins, seen)
    }
    return jsx(astro[name], seen(`${slug}/${name}`, astro[name] as object, out))
  }
  if (typeof type === 'function' && !only) return toAstro(drawnBy(type as (props: Props) => ReactNode, props), twins, seen)
  throw new Error(`no package has ${only ?? (type as { displayName?: string }).displayName ?? String(type)}`)
}

/** Data with markup in it, as in a list of links that each have an icon. */
function inData(value: unknown, twins: Twin[], seen: Seen): unknown {
  if (isValidElement(value)) {
    const content = toAstro(value, twins, seen)
    return createComponent((result) => render`${renderJSX(result, content)}`)
  }
  if (typeof value === 'function') return (...given: unknown[]) => inData(value(...given), twins, seen)
  if (Array.isArray(value)) return value.map((item) => inData(item, twins, seen))
  if (value && Object.getPrototypeOf(value) === Object.prototype)
    return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, inData(item, twins, seen)]))
  return value
}

/** A component that only the Astro package has, for use in an example. */
export function astroOnly(astroName: string): ComponentType<Props> {
  return Object.assign(() => null, { astroName })
}

/** One example that has to be written twice, because the two are used differently. */
export interface Pair {
  react: ReactElement | null
  astro: ReactElement
  /** Selector of what the two draw by different means, such as a code editor. It is left out of the comparison. */
  except?: string
  /** Selector of the element that only Astro has around the parts, for its script to find them. Its content takes its place. */
  unwrap?: string
  /** For what floats beside another part: React gives it a place in its style, Astro in classes that its script goes on from. */
  floats?: boolean
}
export type Example = ReactElement | Pair
export const reactOf = (example: Example): ReactElement | null => (isValidElement(example) ? example : example.react)
export const optionsOf = (example: Example): Omit<Pair, 'react' | 'astro'> => (isValidElement(example) ? {} : example)
export const astroOf = (example: Example): ReactElement => (isValidElement(example) ? example : example.astro)
