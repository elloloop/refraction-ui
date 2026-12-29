#!/usr/bin/env node
/**
 * Shows each example in React and in Flutter, takes both pictures and says what differs.
 *
 *   node scripts/parity/compare.mjs                    every component
 *   node scripts/parity/compare.mjs button dialog      these
 *   … --workers 4 --out e2e/parity --width 390 --theme dark
 *
 * Build both apps first: scripts/parity/build.sh. For each picture it writes <name>.png with React,
 * Flutter and their difference, in that order, and report.json with the numbers.
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'
import { chromium } from '@playwright/test'
import { isWrong, look, record, serve } from './shared.mjs'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..')
const { values, positionals } = parseArgs({
  allowPositionals: true,
  options: {
    out: { type: 'string', default: path.join(root, 'e2e/parity') },
    workers: { type: 'string', default: '4' },
    width: { type: 'string', multiple: true, default: ['1280', '390'] },
    theme: { type: 'string', multiple: true, default: ['light', 'dark'] },
    cases: { type: 'string', default: path.join(root, 'docs-site/parity/cases') },
    react: { type: 'string', default: path.join(root, 'docs-site/parity/dist') },
    flutter: { type: 'string', default: path.join(root, 'packages/flutter/example/build/web-parity') },
  },
})
const cases = path.resolve(values.cases)
const HEIGHT = 800
const SCALE = 2
/** Letters keep their own widths, as on a phone or a Mac, instead of whole pixels. */
const FONTS = '--font-render-hinting=none'

async function open(browser, server, width) {
  const page = await browser.newPage({ viewport: { width, height: HEIGHT }, deviceScaleFactor: SCALE, reducedMotion: 'reduce', locale: 'en-US', timezoneId: 'Asia/Kolkata' })
  // Chrome and, except on a Mac, Flutter's engine each divide a wheel step by the screen's scale.
  page.wheelScale = async () => ((await page.evaluate(() => '_flutter' in window)) ? SCALE * SCALE : 1)
  const errors = []
  page.on('pageerror', (error) => errors.push(error.message))
  await page.goto(`http://127.0.0.1:${server.address().port}/`)
  await page.waitForSelector('html[data-ready=true]', { state: 'attached', timeout: 60_000 })
  return { page, errors }
}

async function compare(browser, servers, component) {
  const list = JSON.parse(fs.readFileSync(path.join(cases, `${component}.json`), 'utf8'))
  const folder = path.join(values.out, component)
  fs.rmSync(folder, { recursive: true, force: true })
  fs.mkdirSync(folder, { recursive: true })
  const results = []
  for (const width of values.width.map(Number)) {
    const openBoth = () => Promise.all(servers.map((server) => open(browser, server, width)))
    let sides = await openBoth()
    for (const theme of values.theme)
      for (const [example, states] of Object.entries(list))
        for (const [state, steps] of [['normal', []], ...Object.entries(states)]) {
          const looks = await Promise.allSettled(sides.map(({ page }) => look(page, { component, example, theme, steps }, SCALE)))
          const [react, flutter] = looks.map(({ value, reason }) => value ?? { problems: [`no picture: ${reason.message}`] })
          const result = { example, state, width, theme, problems: { react: react.problems, flutter: flutter.problems } }
          for (const [i, side] of ['react', 'flutter'].entries()) result.problems[side].push(...sides[i].errors.splice(0))
          record(folder, `${example}-${state}-${width}-${theme}.png`, result, react, flutter, { width, height: HEIGHT }, SCALE)
          results.push(result)
          if (looks.some(({ status }) => status === 'rejected')) {
            await Promise.all(sides.map(({ page }) => page.close()))
            sides = await openBoth()
          }
        }
    await Promise.all(sides.map(({ page }) => page.close()))
  }
  fs.writeFileSync(path.join(folder, 'report.json'), JSON.stringify(results, null, 2))
  const wrong = results.filter(isWrong)
  console.log(`${component}: ${results.length} pictures, ${wrong.length} with differences`)
  return wrong.length
}

const known = fs.readdirSync(cases).map((file) => path.basename(file, '.json')).sort()
const unknown = positionals.filter((name) => !known.includes(name))
if (unknown.length) throw new Error(`No examples for ${unknown.join(', ')}`)
const queue = positionals.length ? [...positionals] : known
const servers = await Promise.all([serve(path.resolve(values.react)), serve(path.resolve(values.flutter))])
const browser = await chromium.launch({ args: [FONTS, '--disable-lcd-text', ...(process.env.REFRACTION_CHROME_ARGS?.split(' ') ?? [])] })
let wrong = 0
await Promise.all(
  Array.from({ length: Number(values.workers) }, async () => {
    for (let component = queue.shift(); component; component = queue.shift()) wrong += await compare(browser, servers, component)
  }),
)
await browser.close()
for (const server of servers) server.close()
process.exitCode = wrong ? 1 : 0
