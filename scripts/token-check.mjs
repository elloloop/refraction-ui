#!/usr/bin/env node
/**
 * Says where a component draws something that no token controls.
 *
 *   node scripts/token-check.mjs button switch     these components, web and Flutter
 *   node scripts/token-check.mjs --all [--summary]
 *
 * Exits with 1 when it finds anything. A line that has to be literal, such as
 * another company's logo, says so on the line or the one above:
 *   token-check: allow <why>
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const args = process.argv.slice(2)
const packages = path.join(root, 'packages')
const widgetDirs = [
  path.join(packages, 'flutter/lib/src/components'),
  path.join(packages, 'flutter_media/lib/src/components'),
]

const PALETTE = '(?:slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose)'
const PAINT = '(?:bg|text|border(?:-[xytrbl])?|ring|ring-offset|fill|stroke|from|via|to|outline|divide|shadow|accent|caret|decoration|placeholder)'
const WEB = [
  ['colour', new RegExp(`\\b${PAINT}-(?:${PALETTE}-\\d{2,3}|white|black)\\b`, 'g')],
  ['colour', /#(?:[0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})\b(?=['"`;,)\]\s])/g],
  ['colour', /\b(?:rgba?|hsla?|oklch)\(\s*\d[^)]*\)/g],
  ['corner', /\brounded(?:-(?:[trbl]|tl|tr|bl|br|[se]{1,2}))?(?:-(?:xl|2xl|3xl))?(?=[\s'"`])(?!-)/g],
  ['corner', /\brounded(?:-\w+)?-\[\d[^\]]*\]/g],
  ['size', /\b(?:text|leading|tracking)-\[\d[^\]]*\]/g],
  ['shadow', /(?<=[\s'"`:])shadow(?:-(?:2xl|inner))?(?=[\s'"`])/g],
]
const DART = [
  ['colour', /\bColor(?:\.fromARGB|\.fromRGBO)?\(\s*(?:0x[0-9a-fA-F]+|\d)/g],
  ['colour', /\bColors\.(?!transparent\b)\w+/g],
  ['size', /\bfontSize:\s*\d[\d.]*/g],
  ['corner', /\b(?:BorderRadius|Radius)\.circular\(\s*\d[\d.]*/g],
]

const files = (dir, wanted) =>
  fs.existsSync(dir)
    ? fs.readdirSync(dir, { recursive: true }).map(String).filter((f) => wanted.test(f) && !/\.(stories|test|g)\./.test(f)).map((f) => path.join(dir, f))
    : []
const isComment = (line) => /^\s*(?:\/\/|\*|\/\*)/.test(line)

function scan(file, rules) {
  const lines = fs.readFileSync(file, 'utf8').split('\n')
  return lines.flatMap((line, i) => {
    if (isComment(line) || /token-check: allow \S+/.test(line) || /token-check: allow \S+/.test(lines[i - 1] ?? '')) return []
    // The variable a class falls back from is a token; what is left is not.
    return rules.flatMap(([kind, rule]) => [...line.matchAll(rule)].map(([text]) => ({ kind, text, at: `${path.relative(root, file)}:${i + 1}` })))
  })
}

const dartName = (slug) => slug.replace(/-/g, '_')

/** Components that draw nothing of their own, so there is nothing to brand. */
const UNSTYLED = new Set(['slot', 'emoji-text'])

function check(slug) {
  const web = [slug, `react-${slug}`, `astro-${slug}`].flatMap((name) => files(path.join(packages, name, 'src'), /\.(ts|tsx|astro|css)$/))
  const flutter = widgetDirs.map((dir) => path.join(dir, `${dartName(slug)}.dart`)).filter((file) => fs.existsSync(file))
  const found = [...web.flatMap((f) => scan(f, WEB)), ...flutter.flatMap((f) => scan(f, DART))]

  const text = web.map((f) => fs.readFileSync(f, 'utf8')).join('\n')
  const declared = new Set([...text.matchAll(/variable:\s*['"`](--rfr-[\w-]+)['"`]/g)].map(([, name]) => name))
  const read = new Set([...text.matchAll(/var\(\s*(--rfr-[\w-]+)/g)].map(([, name]) => name))
  for (const name of declared) if (!read.has(name)) found.push({ kind: 'contract', text: `${name} is declared and never read`, at: slug })
  for (const name of read) if (!declared.has(name) && name.startsWith(`--rfr-${slug}-`)) found.push({ kind: 'contract', text: `${name} is read and not declared`, at: slug })
  if (!UNSTYLED.has(slug) && web.some((f) => /className|class=/.test(fs.readFileSync(f, 'utf8'))) && declared.size === 0) found.push({ kind: 'contract', text: 'declares no tokens', at: slug })
  for (const file of flutter) {
    const source = fs.readFileSync(file, 'utf8')
    if (!UNSTYLED.has(slug) && /BoxDecoration|TextStyle|Decorated|textStyle|typography/.test(source) && !/ComponentStyle/.test(source)) found.push({ kind: 'contract', text: 'takes no component style', at: path.relative(root, file) })
  }
  return found
}

const everything = () => {
  const web = fs.readdirSync(packages).filter((n) => fs.existsSync(path.join(packages, n, 'src'))).map((n) => n.replace(/^(react|astro)-/, ''))
  const flutter = widgetDirs.flatMap((dir) => files(dir, /\.dart$/)).map((f) => path.basename(f, '.dart').replace(/_/g, '-'))
  const skip = new Set(['tailwind-config', 'shared', 'meta', 'react', 'astro', 'flutter', 'flutter-media', 'flutter-docs-site', 'cli'])
  return [...new Set([...web, ...flutter])].filter((n) => !skip.has(n)).sort()
}

const slugs = args.includes('--all') ? everything() : args.filter((a) => !a.startsWith('--'))
if (!slugs.length) {
  console.error('usage: node scripts/token-check.mjs <component>… | --all [--summary]')
  process.exit(2)
}
let total = 0
let clean = 0
for (const slug of slugs) {
  const found = check(slug)
  total += found.length
  if (!found.length) clean += 1
  if (args.includes('--summary')) {
    if (found.length) console.log(`${String(found.length).padStart(4)}  ${slug}`)
  } else for (const { kind, text, at } of found) console.log(`${kind.padEnd(8)} ${at}: ${text}`)
}
console.log(`${clean} of ${slugs.length} components clean, ${total} finding(s)`)
process.exit(total ? 1 : 0)
