/**
 * The parity app on a device, with the part of Playwright's page that shared.mjs uses, so that one
 * list of steps drives the browser and the phone.
 */
import { snapshot, nameOf, roleOf } from './checks.mjs'
import { wait } from './device.mjs'

/** As long as Android and iOS take a finger to be held rather than tapped. */
const HELD = 600

export function appPage(base) {
  const ask = async (what, asked = {}) => {
    const response = await fetch(`${base}/${what}?${new URLSearchParams(asked)}`, { signal: AbortSignal.timeout(30_000) })
    if (!response.ok) throw new Error(`the app could not ${what}: ${await response.text()}`)
    return what === 'screenshot' ? Buffer.from(await response.arrayBuffer()) : response.json()
  }
  let at = { x: 0, y: 0 }
  let down = false
  const pointer = (type) => ask('pointer', { type, ...at })
  const nodes = () => ask('nodes')

  /** The nodes that [isMeant], as a locator of Playwright. */
  const locator = (isMeant) => {
    const found = async () => (await nodes()).nodes.filter((node) => !node.hidden && isMeant(node))
    const box = async () => {
      const [node] = await found()
      return node ? { x: node.x, y: node.y, width: node.w, height: node.h } : null
    }
    return {
      isMeant,
      count: async () => (await found()).length,
      first: () => ({ boundingBox: box }),
      or: (other) => locator((node) => isMeant(node) || other.isMeant(node)),
    }
  }
  const says = (name) => (node) => nameOf(node).toLowerCase().includes(name.toLowerCase())

  const page = {
    errors: [],
    /** How the next example is shown: see ParityLayout in lib/parity.dart. */
    layout: 'picture',
    textScale: 1,
    ask,
    nodes,
    screen: () => ask('screen'),
    size: { width: 0, height: 0 },
    viewportSize: () => page.size,
    async show(component, example, theme) {
      down = false
      const scale = page.textScale === null ? {} : { textScale: page.textScale }
      return ask('show', { component, example, theme, layout: page.layout, ...scale })
    },
    async measure() {
      const { items, errors } = await ask('measure')
      page.errors.push(...errors)
      return items
    },
    screenshot: () => ask('screenshot'),
    waitForTimeout: wait,
    mouse: {
      async move(x, y, { steps = 1 } = {}) {
        const from = at
        for (let step = 1; step <= steps; step++) {
          at = { x: from.x + ((x - from.x) * step) / steps, y: from.y + ((y - from.y) * step) / steps }
          if (down) await pointer('move')
        }
      },
      async down() {
        down = true
        await pointer('down')
      },
      async up() {
        if (!down) return
        down = false
        await pointer('up')
      },
      /** A phone has no second button: holding the finger is how the same is asked for. */
      async click(x, y) {
        await page.mouse.move(x, y)
        await page.mouse.down()
        await wait(HELD)
        await page.mouse.up()
      },
      wheel: (dx, dy) => ask('scroll', { ...at, dx, dy }),
    },
    keyboard: {
      press: (name) => ask('key', { name }),
      type: (text) => ask('type', { text }),
    },
    locator: () => ({ ariaSnapshot: async () => snapshot((await nodes()).nodes) }),
    getByRole: (role, { name }) =>
      locator((node) => roleOf(node) === role && (name instanceof RegExp ? name.test(nameOf(node)) : nameOf(node) === name)),
    getByLabel: (name) => locator(says(name)),
    getByText: (name) => locator(says(name)),
  }
  return page
}
