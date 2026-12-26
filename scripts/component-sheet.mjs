#!/usr/bin/env node
/**
 * Draws every story of a component in every theme, light and dark, and
 * measures what a browser really shows.
 *
 *   node scripts/component-sheet.mjs button [--out <folder>] [--json]
 *
 * It reports, and exits with 1 when there is any:
 *   contrast  text below WCAG AA on what is really behind it
 *   literal   a colour on screen that comes from no token of the theme
 *   cut-off   text that its box cuts without an ellipsis
 *   error     a story that does not draw
 *
 * It reads the sources, so nothing has to be built and no server runs.
 */
import { build } from 'esbuild'
import { compile } from '@tailwindcss/node'
import { Scanner } from '@tailwindcss/oxide'
import { chromium } from '@playwright/test'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const args = process.argv.slice(2)
const slug = args.find((arg) => !arg.startsWith('--'))
const option = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : undefined)
if (!slug) {
  console.error('usage: node scripts/component-sheet.mjs <component> [--out <folder>] [--json]')
  process.exit(2)
}

const work = fs.mkdtempSync(path.join(os.tmpdir(), `sheet-${slug}-`))
const out = path.resolve(option('--out') ?? path.join(work, 'sheets'))
fs.mkdirSync(out, { recursive: true })

const sourceOf = (name) => {
  for (const file of ['src/index.ts', 'src/index.tsx']) {
    const full = path.join(root, 'packages', name, file)
    if (fs.existsSync(full)) return full
  }
  return undefined
}

/** Reads this repo's packages from their sources and everything else as an app does. */
const fromSources = {
  name: 'from-sources',
  setup(b) {
    b.onResolve({ filter: /^@refraction-ui\// }, ({ path: id }) => {
      const name = id.slice('@refraction-ui/'.length)
      const file = sourceOf(name === 'react' ? 'react-meta' : name)
      return file ? { path: file } : undefined
    })
    b.onResolve({ filter: /^@\// }, ({ path: id, resolveDir }) =>
      b.resolve(`./docs-site/src/${id.slice(2)}`, { resolveDir: root, kind: 'import-statement', importer: resolveDir }),
    )
    b.onResolve({ filter: /^(react|react-dom)(\/.*)?$/ }, ({ path: id, pluginData }) =>
      pluginData?.pinned
        ? undefined
        : b.resolve(id, { resolveDir: path.join(root, 'docs-site'), kind: 'import-statement', pluginData: { pinned: true } }),
    )
    b.onResolve({ filter: /^next\// }, ({ path: id }) => ({ path: id, namespace: 'next' }))
    b.onLoad({ filter: /.*/, namespace: 'next' }, () => ({
      contents:
        'const React = require("react"); module.exports = ({ children, prefetch, ...p }) => React.createElement(p.src ? "img" : "a", p, children); module.exports.default = module.exports; module.exports.usePathname = () => "/"; module.exports.useRouter = () => ({ push() {} })',
      resolveDir: path.join(root, 'docs-site'),
    }))
  },
}

const storyDir = path.join(root, 'docs-site/src/app/components', slug)
const stories = fs.existsSync(storyDir)
  ? fs.readdirSync(storyDir, { recursive: true }).filter((f) => String(f).endsWith('.stories.tsx')).map((f) => path.join(storyDir, String(f)))
  : []
if (!stories.length) {
  console.error(`no stories in ${path.relative(root, storyDir)}`)
  process.exit(2)
}

const entry = path.join(work, 'entry.tsx')
fs.writeFileSync(
  entry,
  `import * as React from 'react'
import { createRoot } from 'react-dom/client'
import { ToastProvider } from '@refraction-ui/react-toast'
${stories.map((file, i) => `import * as s${i} from ${JSON.stringify(file)}`).join('\n')}
class Guard extends React.Component<any, any> {
  state = { error: null as any }
  static getDerivedStateFromError(error: any) { return { error } }
  render() { return this.state.error ? <pre data-story-error>{String(this.state.error)}</pre> : this.props.children }
}
const all = [${stories.map((_, i) => `s${i}`).join(', ')}]
createRoot(document.getElementById('root')!).render(<ToastProvider>{all.flatMap((file: any) => {
  const { default: meta, __namedExportsOrder, ...rest } = file
  return Object.entries(rest).map(([name, story]: any) => {
    const args = { ...meta.args, ...story.args }
    const Body = story.render ?? meta.render ?? ((a: any) => <meta.component {...a} />)
    const Draw = () => Body(args, { args })
    return <section key={name} data-story={name}><h6 data-chrome>{name}</h6><div data-stage><Guard><Draw /></Guard></div></section>
  })
})}</ToastProvider>)
`,
)

const common = { bundle: true, write: true, logLevel: 'error', absWorkingDir: root, plugins: [fromSources] }
await Promise.all([
  build({
    ...common,
    entryPoints: [entry],
    outfile: path.join(work, 'page.js'),
    format: 'iife',
    jsx: 'automatic',
    define: { 'process.env.NODE_ENV': '"development"', 'process.env': '{}', global: 'window' },
    nodePaths: [path.join(root, 'docs-site/node_modules'), path.join(root, 'node_modules')],
    loader: { '.css': 'empty', '.svg': 'dataurl', '.png': 'dataurl', '.json': 'json', '.woff2': 'empty' },
    sourcemap: false,
  }),
  build({
    ...common,
    stdin: { contents: "export * from '@refraction-ui/tailwind-config'", resolveDir: root },
    outfile: path.join(work, 'theme.mjs'),
    format: 'esm',
    platform: 'node',
    banner: { js: "import { createRequire } from 'node:module'; const require = createRequire(import.meta.url);" },
    nodePaths: [path.join(root, 'packages/tailwind-config/node_modules')],
  }),
])

const theme = await import(pathToFileURL(path.join(work, 'theme.mjs')))
fs.writeFileSync(
  path.join(work, 'tailwind.config.mjs'),
  "import { refractionPreset } from './theme.mjs'\nexport default { presets: [refractionPreset], content: [] }\n",
)
const compiler = await compile(
  `@import ${JSON.stringify(path.join(root, 'docs-site/node_modules/tailwindcss/index.css'))};\n@config "./tailwind.config.mjs";`,
  { base: work, onDependency() {} },
)
const scanner = new Scanner({
  sources: [
    { base: path.join(root, 'packages'), pattern: '*/src/**/*.{ts,tsx}', negated: false },
    { base: storyDir, pattern: '**/*.tsx', negated: false },
  ],
})
const utilities = compiler.build(scanner.scan())

const defaults = fs.readFileSync(path.join(root, 'packages/react-meta/src/styles.css'), 'utf8')
const HSL = /^\d+(\.\d+)? \d+(\.\d+)?% \d+(\.\d+)?%$/
/** Every colour token gets a colour that is written nowhere: a colour on screen that is not one of them is a literal. */
const probeNames = [...new Set([...defaults.matchAll(/^\s*(--[\w-]+):\s*([^;]+);/gm)].filter(([, , v]) => HSL.test(v.trim())).map(([, n]) => n))]
const probe = Object.fromEntries(probeNames.map((name, i) => [name, `${(i * 37) % 360} ${41 + (i % 7)}% ${23 + ((i * 11) % 53)}%`]))

const modes = Object.values(theme.THEMES).flatMap((t) => ['light', 'dark'].map((mode) => ({ id: `${t.name}-${mode}`, theme: t, mode })))
modes.push({ id: 'probe', mode: 'light', vars: probe })

const chrome = `[data-story]{padding:20px 24px;border-bottom:1px dashed #8886}[data-chrome]{font:11px/1.6 monospace;opacity:.55;margin-bottom:10px}body{margin:0;background:hsl(var(--background));color:hsl(var(--foreground));font-family:var(--font-sans,system-ui,sans-serif)}*,*::before,*::after{animation-duration:0s!important;transition-duration:0s!important;caret-color:transparent!important}`

function measure({ isProbe, allowed }) {
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 1
  const pen = canvas.getContext('2d', { willReadFrequently: true })
  const cache = new Map()
  const rgba = (css) => {
    if (!cache.has(css)) {
      pen.clearRect(0, 0, 1, 1)
      pen.fillStyle = 'rgba(0,0,0,0)'
      pen.fillStyle = css
      pen.fillRect(0, 0, 1, 1)
      const [r, g, b, a] = pen.getImageData(0, 0, 1, 1).data
      cache.set(css, [r, g, b, a / 255])
    }
    return cache.get(css)
  }
  const over = (top, under) => [0, 1, 2].map((i) => top[i] * top[3] + under[i] * (1 - top[3])).concat(1)
  const lin = (c) => ((c /= 255) <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4)
  const lum = (c) => 0.2126 * lin(c[0]) + 0.7152 * lin(c[1]) + 0.0722 * lin(c[2])
  const ratio = (a, b) => (Math.max(lum(a), lum(b)) + 0.05) / (Math.min(lum(a), lum(b)) + 0.05)
  const chain = (el) => { const all = []; for (let n = el; n; n = n.parentElement) all.unshift(n); return all }
  const found = []
  const where = (el) => {
    const story = el.closest('[data-story]')?.dataset.story ?? 'outside the stories'
    const name = el.getAttribute('data-slot') ?? el.getAttribute('role') ?? el.tagName.toLowerCase()
    return `${story} · ${name}`
  }
  for (const failed of document.querySelectorAll('[data-story-error]')) found.push({ kind: 'error', where: where(failed), what: failed.textContent.slice(0, 160) })
  const allowedColours = isProbe ? allowed.map((v) => rgba(`hsl(${v})`)) : []
  const fromToken = (c) => allowedColours.some((t) => Math.abs(t[0] - c[0]) < 3 && Math.abs(t[1] - c[1]) < 3 && Math.abs(t[2] - c[2]) < 3)

  for (const el of document.querySelectorAll('body *')) {
    if (el.closest('[data-chrome],[data-story-error],script,style')) continue
    const style = getComputedStyle(el)
    const box = el.getBoundingClientRect()
    if (style.visibility === 'hidden' || style.display === 'none' || box.width < 2 || box.height < 2) continue
    if (isProbe) {
      if (el.closest('[data-brand-colour],img,video,canvas')) continue
      const shown = [['text', style.color, [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim())], ['background', style.backgroundColor, true], ['border', style.borderTopColor, parseFloat(style.borderTopWidth) > 0], ['fill', style.fill, el instanceof SVGGeometryElement && style.fill !== 'none'], ['stroke', style.stroke, el instanceof SVGGeometryElement && style.stroke !== 'none']]
      for (const [part, css, used] of shown) {
        if (!used || !css) continue
        const c = rgba(css)
        // A translucent colour loses precision below a tenth, so it is not judged.
        if (c[3] < 0.1 || fromToken(c)) continue
        found.push({ kind: 'literal', where: where(el), what: `${part} is ${css}, from no token` })
      }
      continue
    }
    const text = [...el.childNodes].filter((n) => n.nodeType === 3).map((n) => n.textContent.trim()).join(' ').trim()
    const field = el.matches('input,textarea') ? el.value || el.placeholder : ''
    if (!text && !field) continue
    if (el.closest('[disabled],[aria-disabled="true"],[aria-hidden="true"],[inert],[data-disabled="true"]')) continue
    if (box.width <= 1 || style.clip === 'rect(0px, 0px, 0px, 0px)' || style.clipPath === 'inset(50%)') continue
    let back = [255, 255, 255, 1]
    let opacity = 1
    let unknown = false
    for (const n of chain(el)) {
      const s = getComputedStyle(n)
      opacity *= parseFloat(s.opacity)
      if (s.backgroundImage !== 'none') unknown = true
      const c = rgba(s.backgroundColor)
      if (c[3] === 1) unknown = false
      back = over(c, back)
    }
    if (opacity < 0.05) continue
    const ink = rgba(!text && field === el.placeholder ? getComputedStyle(el, '::placeholder').color : style.color)
    const front = over([ink[0], ink[1], ink[2], ink[3] * opacity], back)
    const size = parseFloat(style.fontSize)
    const large = size >= 24 || (size >= 18.66 && parseInt(style.fontWeight, 10) >= 700)
    const got = ratio(front, back)
    if (!unknown && got < (large ? 3 : 4.5) - 0.005) found.push({ kind: 'contrast', where: where(el), what: `"${(text || field).slice(0, 40)}" ${got.toFixed(2)}:1` })
    if (text && style.textOverflow !== 'ellipsis' && !style.webkitLineClamp?.match(/\d/) && ((style.overflowX === 'hidden' && el.scrollWidth > el.clientWidth + 1) || (style.overflowY === 'hidden' && el.scrollHeight > el.clientHeight + 2))) found.push({ kind: 'cut-off', where: where(el), what: `"${text.slice(0, 40)}"` })
  }
  return found
}

const script = fs.readFileSync(path.join(work, 'page.js'), 'utf8')
const browser = await chromium.launch()
const problems = new Map()
try {
  const queue = [...modes]
  await Promise.all(
    Array.from({ length: 4 }, async () => {
      for (let m = queue.shift(); m; m = queue.shift()) {
        const page = await browser.newPage({ viewport: { width: 1100, height: 800 }, reducedMotion: 'reduce' })
        const errors = []
        page.on('pageerror', (error) => errors.push(String(error).slice(0, 200)))
        const css = m.vars
          ? `:root{${Object.entries(m.vars).map(([k, v]) => `${k}:${v}`).join(';')}}`
          : theme.generateThemeCSS(m.theme)
        await page.setContent(`<!doctype html><html class="${m.mode === 'dark' ? 'dark' : ''}" data-theme="${m.mode}"><head><style>${defaults}</style><style>${utilities}</style><style>${css}\n${chrome}</style></head><body><div id="root"></div></body></html>`)
        await page.addScriptTag({ content: script })
        await page.waitForTimeout(350)
        const found = await page.evaluate(measure, { isProbe: Boolean(m.vars), allowed: Object.values(probe) })
        for (const error of errors) found.push({ kind: 'error', where: 'page', what: error })
        for (const { kind, where, what } of found) {
          const key = kind === 'contrast' ? `${kind} | ${where} | ${what.replace(/ [\d.]+:1$/, '')}` : `${kind} | ${where} | ${what}`
          const entry = problems.get(key) ?? { kind, where, what, modes: [] }
          entry.modes.push(kind === 'contrast' ? `${m.id} ${what.match(/[\d.]+:1$/)}` : m.id)
          problems.set(key, entry)
        }
        // A frame below the window is not drawn, so the window becomes as tall as the page.
        const height = await page.evaluate(() => (document.querySelector('iframe') ? document.documentElement.scrollHeight : 0))
        if (height > 800) {
          await page.setViewportSize({ width: 1100, height })
          await page.waitForTimeout(350)
        }
        await page.screenshot({ path: path.join(out, `${m.id}.png`), fullPage: true })
        await page.close()
      }
    }),
  )
} finally {
  await browser.close()
}

const list = [...problems.values()]
if (args.includes('--json')) console.log(JSON.stringify({ component: slug, sheets: out, problems: list }, null, 2))
else {
  for (const p of list) console.log(`${p.kind.padEnd(9)} ${p.where}: ${p.what.replace(/ [\d.]+:1$/, '')}\n          ${p.modes.length} of ${modes.length} sheets: ${p.modes.slice(0, 4).join(', ')}${p.modes.length > 4 ? ', …' : ''}`)
  console.log(`${slug}: ${list.length} problem(s); ${modes.length} sheets in ${out}`)
}
process.exit(list.length ? 1 : 0)
