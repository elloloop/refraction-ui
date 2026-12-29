/** What scripts/parity/compare.mjs (browsers) and native.mjs (devices) do the same way. */
import fs from 'node:fs'
import http from 'node:http'
import path from 'node:path'
import pixelmatch from 'pixelmatch'
import { PNG } from 'pngjs'
import { differences, namesApart } from './differences.mjs'

const MARGIN = 16

const kinds = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.wasm': 'application/wasm', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2', '.ttf': 'font/ttf' }

export function serve(folder) {
  const server = http.createServer((request, response) => {
    const asked = decodeURIComponent(new URL(request.url, 'http://x').pathname)
    const file = path.join(folder, asked.endsWith('/') ? `${asked}index.html` : asked)
    if (!file.startsWith(folder) || !fs.existsSync(file)) return response.writeHead(404).end()
    response.writeHead(200, { 'content-type': kinds[path.extname(file)] ?? 'application/octet-stream' })
    fs.createReadStream(file).pipe(response)
  })
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve(server)))
}

/** A page is a browser's, or stands for an app on a device and answers for itself. */
const measured = async (page) => (page.measure ? page.measure() : JSON.parse(await page.evaluate(() => window.parityMeasure())))
const show = (page, shown) => (page.show ? page.show(...shown) : page.evaluate((args) => window.parityShow(...args), shown))

const escaped = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')

/** Where a step points. A name that a screen reader is not given is a difference, not the end of the run. */
async function find(page, [role, name], problems) {
  if (role === 'at') return { x: name[0], y: name[1] }
  if (role !== 'text') {
    const ways = [
      [page.getByRole(role, { name, exact: true })],
      [page.getByRole(role, { name: new RegExp(`^${escaped(name)}\\b`) }), `the name of ${role} "${name}" says more than that`],
      [page.getByLabel(name).or(page.getByText(name)), `"${name}" is not a ${role}`],
    ]
    for (const [target, problem] of ways) {
      const box = (await target.count()) && (await target.first().boundingBox())
      if (!box) continue
      if (problem) problems.push(problem)
      return { x: box.x + box.width / 2, y: box.y + box.height / 2 }
    }
    problems.push(`no ${role} named "${name}"`)
  }
  const text = (await measured(page)).findLast((item) => item.kind === 'text' && item.text === name)
  if (!text) throw new Error(`nothing says "${name}"`)
  return { x: text.x + text.w / 2, y: text.y + text.h / 2 }
}

const pause = (page) => page.waitForTimeout(450)

export async function act(page, steps, problems) {
  for (const [does, ...to] of steps) {
    if (does === 'key') await page.keyboard.press(to[0])
    else if (does === 'type') await page.keyboard.type(to[0], { delay: 40 })
    else if (does === 'wait') await page.waitForTimeout(to[0])
    else if (does === 'wheel') {
      const scale = page.wheelScale ? await page.wheelScale() : 1
      await page.mouse.wheel(to[0] * scale, to[1] * scale)
    }
    else if (does === 'drag') {
      const { x, y } = await find(page, to, problems)
      await page.mouse.move(x, y)
      await page.mouse.down()
      await page.mouse.move(x + to[2], y + to[3], { steps: 8 })
      await page.mouse.up()
    }
    else {
      const { x, y } = await find(page, to, problems)
      await page.mouse.move(x, y)
      if (does === 'rightclick') await page.mouse.click(x, y, { button: 'right' })
      else if (does !== 'hover') await page.mouse.down()
      if (does === 'click') await page.mouse.up()
    }
    await pause(page)
  }
}

/** How much of its place an icon fills: two icons of one size can be drawn bigger and smaller. */
function inkOf(picture, { x, y, w, h }, scale) {
  const [left, top] = [Math.max(0, Math.round(x * scale)), Math.max(0, Math.round(y * scale))]
  const [right, bottom] = [Math.min(picture.width, left + Math.round(w * scale)), Math.min(picture.height, top + Math.round(h * scale))]
  const at = (px, py) => picture.data.subarray((py * picture.width + px) * 4, (py * picture.width + px) * 4 + 3)
  if (left >= right || top >= bottom) return undefined
  const behind = at(left, top)
  const inked = { x: [], y: [] }
  for (let py = top; py < bottom; py++)
    for (let px = left; px < right; px++)
      if (at(px, py).some((byte, i) => Math.abs(byte - behind[i]) > 40)) inked.x.push(px), inked.y.push(py)
  const length = (along) => (along.length ? along.reduce((a, b) => Math.max(a, b)) - along.reduce((a, b) => Math.min(a, b)) + 1 : 0) / scale
  return { w: length(inked.x), h: length(inked.y) }
}

export async function look(page, { component, example, theme, steps }, scale) {
  const problems = []
  // Away first: letting go where the last picture pressed would be a click.
  await page.mouse.move(page.viewportSize().width - 1, page.viewportSize().height - 1)
  await page.mouse.up()
  if (!(await show(page, [component, example, theme]))) return { problems: ['no such example'] }
  await pause(page)
  try {
    await act(page, steps, problems)
  } catch (error) {
    problems.push(error.message)
  }
  const painted = await measured(page)
  const picture = PNG.sync.read(await page.screenshot())
  for (const icon of painted.filter(({ kind }) => kind === 'icon')) icon.ink = inkOf(picture, icon, scale)
  return { problems, painted, picture, names: await page.locator('body').ariaSnapshot() }
}

/** The part of the page that has anything on it, on either side. */
function used(painted, view, scale) {
  const items = painted.filter((item) => item.w < view.width - 1 && item.h < view.height - 1)
  const ends = (start, size, limit) => Math.min(limit, Math.ceil(Math.max(0, ...items.map((item) => item[start] + item[size])) + MARGIN))
  return { width: Math.round(ends('x', 'w', view.width) * scale), height: Math.round(ends('y', 'h', view.height) * scale) }
}

function cropped(picture, { width, height }) {
  const part = new PNG({ width, height })
  PNG.bitblt(picture, part, 0, 0, width, height, 0, 0)
  return part
}

/** React, Flutter and what differs: beside each other, or below each other where they are wide. */
function sheetOf(react, flutter, wanted, scale) {
  // A device rounds a fraction of a pixel its own way.
  const size = { width: Math.min(wanted.width, react.width, flutter.width), height: Math.min(wanted.height, react.height, flutter.height) }
  const { width, height } = size
  const pictures = [cropped(react, size), cropped(flutter, size), new PNG(size)]
  const pixels = pixelmatch(pictures[0].data, pictures[1].data, pictures[2].data, width, height, { threshold: 0.15, includeAA: false })
  const gap = Math.round(8 * scale)
  const across = width <= height * 1.5
  const sheet = new PNG({ width: across ? width * 3 + gap * 2 : width, height: across ? height : height * 3 + gap * 2 })
  sheet.data.fill(128)
  for (const [i, picture] of pictures.entries())
    PNG.bitblt(picture, sheet, 0, 0, width, height, across ? i * (width + gap) : 0, across ? 0 : i * (height + gap))
  return { sheet, pixels }
}

/** Writes the picture of one example and state into [folder], and puts what differs into [result]. */
export function record(folder, file, result, react, flutter, view, scale) {
  if (!react.picture || !flutter.picture) return result
  const { sheet, pixels } = sheetOf(react.picture, flutter.picture, used([...react.painted, ...flutter.painted], view, scale), scale)
  result.file = file
  result.pixels = pixels
  result.differences = differences(react.painted, flutter.painted, view)
  result.names = { react: react.names, flutter: flutter.names }
  result.differences.push(...namesApart(react.names, flutter.names))
  fs.writeFileSync(path.join(folder, result.file), PNG.sync.write(sheet))
  return result
}

export const isWrong = (result) =>
  Boolean(result.differences?.length || result.problems.react.length || result.problems.flutter.length || !result.file)
