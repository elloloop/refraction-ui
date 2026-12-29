#!/usr/bin/env node
/**
 * Shows each example on an iOS simulator or an Android emulator, takes its picture beside React's at
 * the same width and pixel ratio, and checks what only a phone has.
 *
 *   node scripts/parity/native.mjs --platform ios                  every component, on a new simulator
 *   node scripts/parity/native.mjs --platform android button dialog
 *   … --device <id> --components button,dialog --out e2e/parity/native --theme dark --text-size 200
 *
 * The React app has to be built first: scripts/parity/build.sh. One start of the app serves every
 * picture. Into <out>/<platform>/<component>/ go the pictures and report.json, as compare.mjs writes
 * them; checks on the whole screen add to the problems of the light picture at 100 percent.
 *
 * Without --device a simulator or emulator is made and removed again. A given one is not changed, so
 * the checks that need a setting of the system to be changed are left out and listed in checks.json.
 */
import { execFileSync, spawn } from 'node:child_process'
import fs from 'node:fs'
import net from 'node:net'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'
import { chromium } from '@playwright/test'
import { appPage } from './app.mjs'
import { SMALLEST, keyboardProblem, nameOf, sameThings, smallTargets, snapshot, unnamedTargets, unsafe, worksByTouch } from './checks.mjs'
import { androidDevice, iosDevice, wait } from './device.mjs'
import { act, isWrong, look, record, serve } from './shared.mjs'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..')
const { values, positionals } = parseArgs({
  allowPositionals: true,
  options: {
    platform: { type: 'string' },
    device: { type: 'string' },
    components: { type: 'string', multiple: true, default: [] },
    out: { type: 'string', default: path.join(root, 'e2e/parity/native') },
    theme: { type: 'string', multiple: true, default: ['light', 'dark'] },
    'text-size': { type: 'string', multiple: true, default: ['100', '200'] },
    cases: { type: 'string', default: path.join(root, 'docs-site/parity/cases') },
    react: { type: 'string', default: path.join(root, 'docs-site/parity/dist') },
  },
})
const { platform } = values
if (!['ios', 'android'].includes(platform)) throw new Error('Give --platform ios or --platform android')
const cases = path.resolve(values.cases)
const react = path.resolve(values.react)
if (!fs.existsSync(path.join(react, 'index.html'))) throw new Error('Build the React app first: scripts/parity/build.sh')
const known = fs.readdirSync(cases).map((file) => path.basename(file, '.json')).sort()
const asked = [...positionals, ...values.components.flatMap((list) => list.split(','))].filter(Boolean)
const unknown = asked.filter((name) => !known.includes(name))
if (unknown.length) throw new Error(`No examples for ${unknown.join(', ')}`)
const out = path.join(path.resolve(values.out), platform)
fs.mkdirSync(out, { recursive: true })

/** The text size of a browser's settings at 100 percent. */
const BROWSER_TEXT = 16
const START = 15 * 60_000
const OVERLAYS = '[role=dialog], [role=alertdialog], [role=menu], [role=listbox], [role=tooltip]'
const example = path.join(root, 'packages/flutter/example')

const freePort = () =>
  new Promise((resolve) => {
    const server = net.createServer().listen(0, '127.0.0.1', () => {
      const { port } = server.address()
      server.close(() => resolve(port))
    })
  })

async function startApp(device, port) {
  const log = path.join(out, 'flutter-run.log')
  const file = fs.openSync(log, 'w')
  const child = spawn('flutter', ['run', '--device-id', device.id, '--target', 'lib/parity.dart', `--dart-define=PARITY_PORT=${port}`], { cwd: example, stdio: ['pipe', file, file] })
  const stop = () => child.kill()
  cleanups.push(stop)
  const page = appPage(`http://127.0.0.1:${port}`)
  const until = Date.now() + START
  for (;;) {
    if (child.exitCode !== null) throw new Error(`flutter run stopped. See ${log}`)
    try {
      await page.screen()
      return page
    } catch (error) {
      if (Date.now() > until) throw new Error(`The app did not answer: ${error.message}. See ${log}`)
      await wait(2000)
    }
  }
}

/** React as a phone's browser shows it: touch, the phone's size, and the text size of its settings. */
async function openReact(browser, server, view, ratio, textSize) {
  const page = await browser.newPage({
    viewport: view,
    deviceScaleFactor: ratio,
    isMobile: true,
    hasTouch: true,
    reducedMotion: 'reduce',
    locale: 'en-US',
    timezoneId: Intl.DateTimeFormat().resolvedOptions().timeZone,
  })
  const errors = []
  page.on('pageerror', (error) => errors.push(error.message))
  await page.goto(`http://127.0.0.1:${server.address().port}/`)
  await page.waitForSelector('html[data-ready=true]', { state: 'attached', timeout: 60_000 })
  const session = await page.context().newCDPSession(page)
  await session.send('Page.enable')
  await session.send('Page.setFontSizes', { fontSizes: { standard: (BROWSER_TEXT * textSize) / 100 } })
  return { page, errors }
}

/** Shows an example on the whole screen, as an app would have it, and walks its steps. */
async function onScreen(page, shown, steps) {
  page.layout = 'app'
  page.textScale = 1
  page.size = await page.screen()
  await page.show(...shown)
  await wait(300)
  await act(page, steps, [])
  return page.nodes()
}

const lines = async (page) => snapshot((await page.nodes()).nodes)

/** Touch targets, names, safe areas and the keyboard over each field that can be seen. */
async function screenChecks(page, shown, steps, fields) {
  const { screen, nodes } = await onScreen(page, shown, steps)
  const problems = [...smallTargets(nodes, screen, SMALLEST[platform]), ...unnamedTargets(nodes, screen), ...unsafe(nodes, screen)]
  const unchecked = nodes.filter((node) => node.textField && !node.hidden && node.enabled !== 'isFalse' && !fields.has(nameOf(node)))
  for (const field of unchecked) {
    fields.add(nameOf(field))
    await onScreen(page, shown, steps)
    await page.mouse.move(field.x + field.w / 2, field.y + field.h / 2)
    await page.mouse.down()
    await page.mouse.up()
    let now = await page.nodes()
    for (let tries = 0; tries < 15 && !now.screen.keyboard; tries++) {
      await wait(200)
      now = await page.nodes()
    }
    // The page moves the field into view after the keyboard has come.
    await wait(500)
    now = await page.nodes()
    const problem = keyboardProblem(nameOf(field), now.focused, now.screen)
    if (problem) problems.push(problem)
  }
  return problems
}

/** Each way the platform has of going back must close what the steps opened. */
async function backChecks(device, page, shown, steps) {
  const ways =
    platform === 'ios'
      ? [['back swipe', async (screen) => {
          await page.mouse.move(1, screen.height / 2)
          await page.mouse.down()
          await page.mouse.move(screen.width * 0.8, screen.height / 2, { steps: 8 })
          await page.mouse.up()
        }]]
      : [
          ['back button', () => device.back()],
          ...(device.own ? [['back swipe', (screen) => device.backSwipe(screen)]] : []),
        ]
  await onScreen(page, shown, [])
  const closed = await lines(page)
  const problems = []
  for (const [name, goBack] of ways) {
    const { screen } = await onScreen(page, shown, steps)
    if (sameThings(closed, await lines(page))) return ['nothing opens on the whole screen, so going back was not checked']
    // The first back only puts the keyboard away.
    if (platform === 'android' && screen.keyboard) {
      device.back()
      await wait(600)
    }
    await goBack(screen)
    await wait(800)
    if (platform === 'android' && !device.isInFront()) {
      problems.push(`${name} leaves the app instead of closing what is open`)
      device.bringToFront()
      await wait(2000)
    } else if (!sameThings(closed, await lines(page))) {
      problems.push(`${name} does not close what is open`)
    }
  }
  return problems
}

async function compare({ device, app, sides, view, ratio }, component) {
  const list = JSON.parse(fs.readFileSync(path.join(cases, `${component}.json`), 'utf8'))
  const folder = path.join(out, component)
  fs.rmSync(folder, { recursive: true, force: true })
  fs.mkdirSync(folder, { recursive: true })
  const results = []
  let skipped = 0
  for (const [textSize, web] of sides)
    for (const theme of values.theme)
      for (const [name, states] of Object.entries(list)) {
        const fields = new Set()
        for (const [state, steps] of [['normal', []], ...Object.entries(states)]) {
          if (!worksByTouch(steps)) {
            skipped++
            continue
          }
          const shown = { component, example: name, theme, steps }
          Object.assign(app, { layout: 'picture', textScale: textSize / 100, size: view })
          const looks = await Promise.allSettled([web.page, app].map((page) => look(page, shown, ratio)))
          const [ofReact, ofFlutter] = looks.map(({ value, reason }) => value ?? { problems: [`no picture: ${reason.message}`] })
          const result = { example: name, state, width: view.width, theme, platform, textSize, problems: { react: ofReact.problems, flutter: ofFlutter.problems } }
          result.problems.react.push(...web.errors.splice(0))
          const file = `${name}-${state}-${view.width}-${theme}${textSize === 100 ? '' : `-text${textSize}`}.png`
          record(folder, file, result, ofReact, ofFlutter, view, ratio)
          if (textSize === 100 && theme === values.theme[0]) {
            const opens = (await web.page.locator(OVERLAYS).filter({ visible: true }).count()) > 0
            try {
              const found = await screenChecks(app, [component, name, theme], steps, fields)
              if (found.length) device.capture(path.join(folder, `${name}-${state}-screen.png`))
              if (opens && steps.length) found.push(...(await backChecks(device, app, [component, name, theme], steps)))
              result.problems.flutter.push(...found)
            } catch (error) {
              result.problems.flutter.push(`not checked on the whole screen: ${error.message}`)
            }
          }
          result.problems.flutter.push(...app.errors.splice(0))
          results.push(result)
          // An app that no longer answers ends the run here rather than failing every picture after it.
          await app.screen()
        }
      }
  fs.writeFileSync(path.join(folder, 'report.json'), JSON.stringify(results, null, 2))
  const wrong = results.filter(isWrong)
  console.log(`${component}: ${results.length} pictures, ${wrong.length} with differences, ${skipped} hover states left out`)
  return wrong.length
}

/** The app must take up the text size the user has chosen in the settings of the phone. */
async function textSettingCheck(device, app) {
  if (!device.own) return { notRun: ['the text size setting of the system', ...(platform === 'android' ? ['back swipe'] : [])] }
  const problems = []
  for (const [percent, isRight] of [[200, (scale) => scale >= 1.5], [100, (scale) => Math.abs(scale - 1) < 0.05]]) {
    device.textSize(percent)
    await wait(3000)
    const { textScale } = await app.screen()
    if (!isRight(textScale)) problems.push(`with the text size setting at ${percent} percent the app is told ${textScale}`)
  }
  return { problems }
}

execFileSync('node', [path.join(root, 'scripts/parity/registry.mjs')], { stdio: 'inherit' })
const cleanups = []
const cleanUp = () => {
  for (const undo of cleanups.splice(0).reverse()) {
    try {
      undo()
    } catch (error) {
      console.error(`Could not clean up: ${error.message}`)
    }
  }
}
for (const signal of ['SIGINT', 'SIGTERM'])
  process.on(signal, () => {
    cleanUp()
    process.exit(130)
  })

try {
  const device = await (platform === 'ios' ? iosDevice : androidDevice)(values.device)
  cleanups.push(device.remove)
  const port = await freePort()
  device.forward(port)
  cleanups.push(() => device.unforward(port))
  const app = await startApp(device, port)

  const screen = await app.screen()
  const view = { width: Math.floor(screen.width - screen.left - screen.right), height: Math.floor(screen.height - screen.top - screen.bottom) }
  const server = await serve(react)
  cleanups.push(() => server.close())
  const browser = await chromium.launch({ args: ['--font-render-hinting=none', '--disable-lcd-text'] })
  cleanups.push(() => void browser.close())
  const sides = []
  for (const textSize of values['text-size'].map(Number)) sides.push([textSize, await openReact(browser, server, view, screen.ratio, textSize)])

  const checks = await textSettingCheck(device, app)
  fs.writeFileSync(path.join(out, 'checks.json'), JSON.stringify(checks, null, 2))
  let wrong = checks.problems?.length ?? 0
  for (const component of asked.length ? asked : known) wrong += await compare({ device, app, sides, view, ratio: screen.ratio }, component)
  process.exitCode = wrong ? 1 : 0
} finally {
  cleanUp()
}
