import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { act, createElement } from 'react'
import type { Root } from 'react-dom/client'
import { JSDOM } from 'jsdom'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import { createComponent, render, renderJSX } from 'astro/runtime/server/index.js'
import { describe, expect, it } from 'vitest'
import { compare, snapshot } from './snapshot'
import { adaptersIn, astroOf, optionsOf, reactOf, toAstro, type Example, type Seen, type Twin } from './to-astro'

const packages = resolve(__dirname, '../..')
const slugs = readdirSync(packages)
  .filter((name) => name.startsWith('astro-') && name !== 'astro-meta')
  .map((name) => name.slice('astro-'.length))

const dom = new JSDOM('<!doctype html><html><body></body></html>', { pretendToBeVisual: true, url: 'https://example.com/' })
const { window } = dom
for (const key of ['document', 'navigator', 'Node', 'NodeFilter', 'Element', 'HTMLElement', 'SVGElement', 'getComputedStyle', 'requestAnimationFrame', 'cancelAnimationFrame', 'localStorage', 'MutationObserver', 'Event', 'CustomEvent', 'KeyboardEvent', 'location'] as const)
  Object.defineProperty(globalThis, key, { value: window[key as never], configurable: true, writable: true })
Object.defineProperty(globalThis, 'window', { value: window, configurable: true })
Object.assign(window, {
  // The window is wide, as a server draws it: Astro's scripts, which rearrange for a phone, do not run here.
  matchMedia: (query: string) => ({ matches: query === '(min-width: 768px)', addEventListener() {}, removeEventListener() {}, addListener() {}, removeListener() {} }),
  scrollTo() {},
})
class Observer {
  observe() {}
  unobserve() {}
  disconnect() {}
  takeRecords() { return [] }
}
Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true, ResizeObserver: Observer, IntersectionObserver: Observer })
Object.assign(window, { ResizeObserver: Observer, IntersectionObserver: Observer })
window.Element.prototype.scrollIntoView = () => {}

const { createRoot } = await import('react-dom/client')

const sourceOf = (folder: string) =>
  ['index.ts', 'index.tsx'].map((file) => join(packages, folder, 'src', file)).find((file) => existsSync(file))

/**
 * What is compared for an adapter: the example the components page shows for
 * it, and `examples/<slug>.tsx` for the parts and states that one leaves out.
 * Every export of that file is an example, and a default one takes the place
 * of the docs example, where a component is put together differently in Astro.
 */
const docs = resolve(packages, '../docs-site/src/app/components')
const exampleFiles = (slug: string) =>
  [join(docs, slug === 'sidebar' ? 'sidebar-component' : slug, 'preview.tsx'), join(__dirname, 'examples', `${slug}.tsx`)].filter((file) =>
    existsSync(file),
  )

async function twinsOf(slug: string): Promise<Twin[]> {
  const used = new Set([slug, ...adaptersIn(exampleFiles(slug), (file) => (existsSync(file) ? readFileSync(file, 'utf8') : undefined))])
  return Promise.all(
    [...used].map(async (name) => {
      const react = sourceOf(`react-${name}`)
      const astro = sourceOf(`astro-${name}`)
      return { slug: name, react: react && (await import(react)), astro: astro ? await import(astro) : {} }
    }),
  )
}

async function renderReact(example: Example): Promise<Element> {
  window.document.body.innerHTML = '<div id="root"></div>'
  const host = window.document.getElementById('root')!
  let root: Root | undefined
  await act(async () => {
    root = createRoot(host)
    root.render(reactOf(example))
  })
  // React sets the state of a field without writing it down, and a copy of the page would lose it.
  for (const option of window.document.querySelectorAll('option')) option.toggleAttribute('selected', option.selected)
  for (const box of window.document.querySelectorAll<HTMLInputElement>('input[type=checkbox], input[type=radio]')) box.toggleAttribute('checked', box.checked)
  const copy = window.document.createElement('div')
  copy.innerHTML = host.innerHTML + [...window.document.body.children].filter((el) => el !== host).map((el) => el.outerHTML).join('')
  await act(async () => root!.unmount())
  return copy
}

async function renderAstro(example: Example, twins: Twin[], seen?: Seen): Promise<string> {
  const container = await AstroContainer.create()
  return container.renderToString(createComponent((result) => render`${renderJSX(result, toAstro(astroOf(example), twins, seen))}`))
}

const pageOf = (html: string) => {
  const page = window.document.createElement('div')
  page.innerHTML = html
  return page
}

/** What no page may hold, whatever it shows. */
function faults(html: string): string[] {
  const markup = html.split(/<script\b[\s\S]*?<\/script\b[^>]*>/i).join('')
  const found = [...markup.matchAll(/.{0,40}(?:undefined|\[object |\bNaN\b).{0,20}/g)].map(([text]) => `writes ${text}`)
  for (const [tag, name] of markup.matchAll(/<([a-z][\w-]*)(?:"[^"]*"|[^">])*>/g)) {
    const names = [...tag.replace(/="[^"]*"/g, '=').matchAll(/\s([^\s=>/]+)/g)].map((match) => match[1])
    // The browser keeps the first, so what the page asks for is lost.
    for (const twice of new Set(names.filter((one, i) => names.indexOf(one) !== i))) found.push(`writes ${twice} twice on a <${name}>`)
    for (const [, on] of tag.matchAll(/\s(multiple|disabled|checked|selected|readonly|required|hidden|open|inert|autofocus|loop|muted|controls)="false"/g))
      found.push(`writes ${on}="false", which is on, on a <${name}>`)
  }
  return found
}

const pressable = 'button, a[href], input:not([type=hidden]), select, textarea, summary, [role=button], [role=link], [role=checkbox], [role=switch], [role=tab], [role=menuitem], [role=option], [role=combobox], [role=slider]'

/** What a screen reader would trip over. `twice` is the example two times on one page, and `written` its source. */
function barriers(twice: Element, written: string): string[] {
  const found: string[] = []
  const say = (el: Element) => (el.cloneNode() as Element).outerHTML.replace(/ (?:class|style|data-[\w-]+)="[^"]*"/g, '').slice(0, 160)
  const ids = [...twice.querySelectorAll('[id]')].map((el) => el.id)
  for (const id of new Set(ids.filter((one, i) => ids.indexOf(one) !== i && !written.includes(one)))) found.push(`gives the id "${id}" to two elements`)
  for (const el of twice.querySelectorAll('*'))
    for (const name of ['for', 'aria-labelledby', 'aria-describedby', 'aria-controls', 'aria-activedescendant', 'list'])
      for (const id of el.getAttribute(name)?.split(/\s+/) ?? [])
        if (id && !ids.includes(id) && !written.includes(id)) found.push(`has ${name}="${id}", which is not there, on ${say(el)}`)
  for (const el of twice.querySelectorAll('img:not([alt])')) if (!el.closest('[aria-hidden=true]')) found.push(`has a picture without alt: ${say(el)}`)
  for (const el of twice.querySelectorAll<HTMLInputElement>(pressable)) {
    if (el.closest('[aria-hidden=true], [hidden], .hidden')) continue
    const around = el.parentElement?.closest('button, a[href], [role=button], [role=link], [role=checkbox], [role=switch], [role=tab], [role=menuitem], [role=option]')
    if (around && twice.contains(around)) found.push(`has ${say(el)} inside ${say(around)}`)
    const copy = el.cloneNode(true) as Element
    copy.querySelectorAll('[aria-hidden=true], script, style').forEach((part) => part.remove())
    const named = ['aria-label', 'title', 'placeholder'].some((name) => el.getAttribute(name)?.trim())
    const labels = el.closest('label') || el.hasAttribute('aria-labelledby') || (el.id && twice.querySelector(`label[for="${el.id}"]`))
    const inside = /^(INPUT|SELECT|TEXTAREA)$/.test(el.tagName) ? el.value && /^(submit|reset|button)$/.test(el.type) : copy.textContent?.trim() || copy.querySelector('img[alt]:not([alt=""]), [aria-label]')
    if (!named && !labels && !inside) found.push(`has nothing to call ${say(el)}`)
  }
  return found
}

/** What a page gives to a component arrives, and wins over what the component says itself. */
async function ownAttributes(example: Example, twins: Twin[]): Promise<string[]> {
  const found: string[] = []
  for (const asText of [true, false]) {
    const given: { name: string; named: boolean }[] = []
    const html = await renderAstro(example, twins, (name, _component, props) => {
      // While it loads, the words for that time are its name. A toaster has one only while it holds a toast.
      const n = given.push({ name, named: !props.loading && name !== 'toast/Toaster' })
      const style = asText && !props.style ? `--own:${n}` : { ...(props.style as object), '--own': n }
      return { ...props, class: [props.class, `own-${n}`].filter(Boolean).join(' '), 'data-own': n, 'aria-label': `Own ${n}.`, style }
    })
    found.push(...faults(html).filter((line) => line.includes('twice')))
    const page = pageOf(html)
    given.forEach(({ name, named }, i) => {
      const n = i + 1
      const el = page.querySelector(`[data-own="${n}"]`)
      if (!el) return found.push(`${name} drops the attributes a page gives it`)
      // The name of a field's group goes to the field, and an avatar adds its presence to it.
      // A spinner writes it out, for screen readers that pass over the name of a status.
      const isNamed = page.querySelector(`[aria-label^="Own ${n}."]`) ?? [...page.querySelectorAll('span')].find((part) => part.textContent === `Own ${n}.`)
      if (named && !isNamed) found.push(`${name} does not take aria-label`)
      if (!page.querySelector(`.own-${n}`)) found.push(`${name} does not take class`)
      if (!page.querySelector(`[style*="--own:${n}"]`)) found.push(`${name} does not take style as ${asText ? 'text' : 'an object'}`)
    })
  }
  return [...new Set(found)]
}

/** Props for which false says more than nothing: a row that can be chosen, and is not. */
const says = new Set(['table/TableRow selected'])

/** `on={false}` is the same as no `on`, for each prop of a component without a default of its own. */
async function offProps(example: Example, twins: Twin[], html: string): Promise<string[]> {
  const off: Seen = (name, component, props) => {
    const [, inner = '', attributes = ''] = /interface Props([\s\S]*?)\n}([\s\S]*?) = Astro\.props/.exec(component.moduleId ? readFileSync(component.moduleId, 'utf8') : '') ?? []
    const names = [...inner.matchAll(/^ {2}(\w+)\?: boolean$/gm)].map((match) => match[1])
    const usuallyOn = new Set([...attributes.matchAll(/(\w+)(?:: \w+)? = (?!false\b)/g)].map((match) => match[1]))
    return { ...Object.fromEntries(names.filter((prop) => !usuallyOn.has(prop) && !says.has(`${name} ${prop}`)).map((prop) => [prop, false])), ...props }
  }
  const page = await renderAstro(example, twins, off)
  return [...faults(page), ...compare(snapshot(pageOf(page)), snapshot(pageOf(html)))].map((line) => `with every prop that is off given as false: ${line}`)
}

describe('every Astro adapter renders what its React sibling renders', () => {
  it.each(slugs)('%s', async (slug) => {
    const files = exampleFiles(slug)
    expect(files, `give the docs of ${slug} a preview.tsx or write __tests__/examples/${slug}.tsx`).not.toEqual([])
    const twins = await twinsOf(slug)
    const used = new Set<unknown>()
    const wrong: string[] = []
    const written = files.map((file) => readFileSync(file, 'utf8')).join('\n')
    const examples = await Promise.all(files.map((file) => import(file) as Promise<Record<string, Example | (() => Example)>>))
    if (examples.length === 2 && 'default' in examples[1]) examples.shift()
    for (const file of examples)
      for (const [name, exported] of Object.entries(file)) {
        const example = typeof exported === 'function' ? createElement(exported as never) : exported
        const html = await renderAstro(example, twins, (_name, component, props) => {
          used.add(component)
          return props
        })
        const twice = pageOf(html + (await renderAstro(example, twins)))
        const alsoInReact = reactOf(example) ? barriers(pageOf((await renderReact(example)).innerHTML + (await renderReact(example)).innerHTML), written) : []
        const found = [...faults(html), ...barriers(twice, written).filter((line) => !alsoInReact.includes(line)), ...(await ownAttributes(example, twins)), ...(await offProps(example, twins, html))]
        if (reactOf(example)) {
          const page = pageOf(html)
          const sibling = await renderReact(example)
          const { except, unwrap, floats } = optionsOf(example)
          if (except) for (const side of [page, sibling]) side.querySelectorAll(except).forEach((el) => el.remove())
          if (unwrap) page.querySelectorAll(unwrap).forEach((el) => el.replaceWith(...el.childNodes))
          if (floats) {
            page.querySelectorAll('.absolute').forEach((el) => el.classList.remove('absolute', 'left-0', 'start-0', 'top-full', 'mt-1', 'w-max'))
            for (const el of sibling.querySelectorAll<HTMLElement>('[style*="position: fixed"]')) {
              el.classList.remove('w-max')
              for (const property of ['position', 'top', 'left', 'visibility', 'transform-origin', 'max-height', 'overflow-y']) el.style.removeProperty(property)
            }
          }
          // A block of code and a log are tab stops until they find that nothing scrolls. React's
          // effect has looked by now; Astro's script does not run here.
          for (const side of [page, sibling]) side.querySelectorAll('pre, [role=log]').forEach((el) => el.removeAttribute('tabindex'))
          found.push(...compare(snapshot(page), snapshot(sibling)))
        }
        wrong.push(...found.map((line) => `${name}: ${line}`))
      }
    const { astro } = twins.find((twin) => twin.slug === slug)!
    for (const [name, component] of Object.entries(astro))
      if ('isAstroComponentFactory' in Object(component) && !used.has(component)) wrong.push(`${name} is in no example`)
    if (wrong.length) throw new Error(`not what React renders:\n${wrong.join('\n')}`)
  }, 30_000)
})
