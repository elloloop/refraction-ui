import { CliError, type Io } from '../io.js'
import { Browser } from './connection.js'
import { buildTree, findByName, flatten, isInteractive, type AXNode, type Box, type LayoutNode, type TreeOptions } from './tree.js'

export interface View {
  width: number
  height: number
  /** Image pixels for each CSS pixel. */
  scale: number
  dark: boolean
  /** Phones and tablets: touch, and a page laid out for the device's width. */
  mobile: boolean
}

export interface Shot {
  png: Buffer
  width: number
  height: number
}

const LOAD_TIMEOUT_MS = 30_000
/** A development server may keep a request open for ever, so quiet is only waited for this long. */
const QUIET_TIMEOUT_MS = 5000
const SELECTOR_TIMEOUT_MS = 10_000
/** Chrome cannot make a picture taller than this. */
const MAX_IMAGE_SIDE = 16_384

/** Opens a page, hands it over, and closes the browser whatever happens. */
export async function withPage<T>(io: Io, view: View, use: (page: Page) => Promise<T>): Promise<T> {
  const browser = await Browser.launch(io)
  try {
    return await use(await Page.create(browser, view))
  } finally {
    await browser.close()
  }
}

export class Page {
  /** What the page reported as an error, in order. */
  readonly errors: string[] = []

  private constructor(
    private readonly browser: Browser,
    private readonly session: string,
    private readonly view: View,
  ) {}

  static async create(browser: Browser, view: View): Promise<Page> {
    const { targetId } = await browser.send<{ targetId: string }>('Target.createTarget', { url: 'about:blank' })
    const { sessionId } = await browser.send<{ sessionId: string }>('Target.attachToTarget', { targetId, flatten: true })
    const page = new Page(browser, sessionId, view)
    page.watchErrors()
    await Promise.all(['Page.enable', 'Runtime.enable', 'Log.enable', 'DOM.enable', 'Accessibility.enable'].map((method) => page.send(method)))
    await page.send('Page.setLifecycleEventsEnabled', { enabled: true })
    await page.resize(view.width, view.height)
    await page.send('Emulation.setEmulatedMedia', {
      features: [
        { name: 'prefers-color-scheme', value: view.dark ? 'dark' : 'light' },
        // Pictures of something half way through moving are different every time.
        { name: 'prefers-reduced-motion', value: 'reduce' },
      ],
    })
    return page
  }

  private send<T = Record<string, unknown>>(method: string, params?: Record<string, unknown>): Promise<T> {
    return this.browser.send<T>(method, params, this.session)
  }

  private watchErrors(): void {
    this.browser.on('Runtime.exceptionThrown', this.session, ({ exceptionDetails }) => {
      const { text, exception } = exceptionDetails as { text: string; exception?: { description?: string } }
      this.errors.push(exception?.description?.split('\n')[0] ?? text)
    })
    this.browser.on('Log.entryAdded', this.session, ({ entry }) => {
      const { level, text, url } = entry as { level: string; text: string; url?: string }
      // A browser asks for this by itself, so its absence is not the page's mistake.
      if (url && new URL(url).pathname === '/favicon.ico') return
      if (level === 'error') this.errors.push(url ? `${text} (${url})` : text)
    })
    this.browser.on('Runtime.consoleAPICalled', this.session, ({ type, args }) => {
      if (type !== 'error') return
      this.errors.push((args as { value?: unknown; description?: string }[]).map((arg) => String(arg.value ?? arg.description ?? '')).join(' ').split('\n')[0])
    })
  }

  private async resize(width: number, height: number): Promise<void> {
    await this.send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: this.view.scale, mobile: this.view.mobile })
    // A page asks `(pointer: coarse)` to know that it is used with a finger.
    await this.send('Emulation.setTouchEmulationEnabled', { enabled: this.view.mobile })
  }

  async open(url: string): Promise<void> {
    let loaded = () => {}
    let quiet = () => {}
    const load = new Promise<void>((resolve) => (loaded = resolve))
    const idle = new Promise<void>((resolve) => (quiet = resolve))
    const stop = this.browser.on('Page.lifecycleEvent', this.session, ({ name }) => {
      if (name === 'load') loaded()
      if (name === 'networkIdle') quiet()
    })
    const { errorText } = await this.send<{ errorText?: string }>('Page.navigate', { url })
    if (errorText) throw new CliError(`Could not open ${url}: ${errorText}.`, 'Check that the app is running and the address is right.')
    if (!(await within(load, LOAD_TIMEOUT_MS))) throw new CliError(`${url} did not finish loading in ${LOAD_TIMEOUT_MS / 1000} seconds.`)
    await within(idle, QUIET_TIMEOUT_MS)
    stop()
    await this.settle()
  }

  /** Waits for fonts and for what was just changed to be drawn. */
  async settle(): Promise<void> {
    await this.evaluate('document.fonts.ready.then(() => new Promise((done) => requestAnimationFrame(() => requestAnimationFrame(() => done(true)))))')
  }

  async waitFor(selector: string): Promise<void> {
    const found = await this.evaluate<boolean>(`new Promise((done, fail) => {
      const selector = ${JSON.stringify(selector)}
      const end = performance.now() + ${SELECTOR_TIMEOUT_MS}
      const look = () => {
        try {
          if (document.querySelector(selector)) return done(true)
        } catch (error) { return fail(error) }
        if (performance.now() > end) return done(false)
        setTimeout(look, 50)
      }
      look()
    })`)
    if (!found) throw new CliError(`Nothing on the page matched ${selector} in ${SELECTOR_TIMEOUT_MS / 1000} seconds.`)
    await this.settle()
  }

  async evaluate<T>(expression: string): Promise<T> {
    const { result, exceptionDetails } = await this.send<{ result: { value: T }; exceptionDetails?: { text: string; exception?: { description?: string } } }>('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true })
    if (exceptionDetails) throw new CliError(`The page refused: ${exceptionDetails.exception?.description?.split('\n')[0] ?? exceptionDetails.text}`)
    return result.value
  }

  async layout(options?: TreeOptions): Promise<LayoutNode[]> {
    const { nodes } = await this.send<{ nodes: AXNode[] }>('Accessibility.getFullAXTree')
    const { x, y } = await this.evaluate<{ x: number; y: number }>('({ x: scrollX, y: scrollY })')
    const boxes = new Map<number, Box>()
    await Promise.all(
      nodes.map(async ({ backendDOMNodeId, ignored }) => {
        if (backendDOMNodeId === undefined || ignored) return
        const box = await this.boxOf(backendDOMNodeId)
        if (box) boxes.set(backendDOMNodeId, { ...box, x: box.x + Math.round(x), y: box.y + Math.round(y) })
      }),
    )
    return buildTree(nodes, boxes, options)
  }

  /** Where an element is in the window, or `undefined` when it is not drawn. */
  private async boxOf(backendNodeId: number): Promise<Box | undefined> {
    try {
      const { quads } = await this.send<{ quads: number[][] }>('DOM.getContentQuads', { backendNodeId })
      if (!quads.length) return undefined
      const xs = quads.flatMap((quad) => quad.filter((_, index) => index % 2 === 0))
      const ys = quads.flatMap((quad) => quad.filter((_, index) => index % 2 === 1))
      const [left, top] = [Math.min(...xs), Math.min(...ys)]
      return { x: Math.round(left), y: Math.round(top), width: Math.round(Math.max(...xs) - left), height: Math.round(Math.max(...ys) - top) }
    } catch {
      // Chrome answers with an error for a node that has no box, such as the document.
      return undefined
    }
  }

  /** Clicks what a person would call `name`. */
  async click(name: string): Promise<void> {
    const layout = await this.layout()
    const target = findByName(layout, name)
    if (!target) {
      const names = flatten(layout).filter((node) => isInteractive(node) && node.name).map((node) => node.name)
      throw new CliError(`Nothing to click is called ${name}.`, names.length ? `The page has ${[...new Set(names)].slice(0, 20).join(', ')}.` : undefined)
    }
    const box = target.box!
    const middle = box.y + box.height / 2
    const scrolled = await this.evaluate<{ x: number; y: number }>(`(scrollTo({ top: ${middle} - innerHeight / 2, behavior: 'instant' }), { x: scrollX, y: scrollY })`)
    const at = { x: box.x + box.width / 2 - scrolled.x, y: middle - scrolled.y, button: 'left', clickCount: 1 }
    await this.send('Input.dispatchMouseEvent', { ...at, type: 'mouseMoved', button: 'none' })
    await this.send('Input.dispatchMouseEvent', { ...at, type: 'mousePressed' })
    await this.send('Input.dispatchMouseEvent', { ...at, type: 'mouseReleased' })
    await this.settle()
  }

  /** Numbers the things a person can use, and returns them in that order. */
  async annotate(): Promise<LayoutNode[]> {
    const marked = flatten(await this.layout()).filter((node) => isInteractive(node) && node.box && node.box.width > 0 && node.box.height > 0)
    await this.evaluate(`(() => {
      const layer = document.createElement('div')
      layer.style.cssText = 'position:absolute;left:0;top:0;width:0;height:0;z-index:2147483647;pointer-events:none'
      for (const [index, box] of ${JSON.stringify(marked.map((node) => node.box))}.entries()) {
        const mark = document.createElement('div')
        mark.style.cssText = 'position:absolute;box-sizing:border-box;border:2px solid #d6006c;left:' + box.x + 'px;top:' + box.y + 'px;width:' + box.width + 'px;height:' + box.height + 'px'
        const label = document.createElement('span')
        label.textContent = String(index + 1)
        label.style.cssText = 'position:absolute;left:-2px;top:' + (box.y < 16 ? 0 : -16) + 'px;font:bold 11px/14px monospace;background:#d6006c;color:#fff;padding:0 3px'
        mark.append(label)
        layer.append(mark)
      }
      document.documentElement.append(layer)
    })()`)
    return marked
  }

  /** `fit` is an element to crop to; `fullPage` is everything there is to scroll to. */
  async screenshot(options: { fullPage?: boolean; fit?: string } = {}): Promise<Shot> {
    const { width, scale } = this.view
    let clip: Box | undefined
    if (options.fullPage) {
      const height = await this.evaluate<number>('Math.ceil(Math.max(document.documentElement.scrollHeight, document.body?.scrollHeight ?? 0))')
      clip = { x: 0, y: 0, width, height: Math.min(height, Math.floor(MAX_IMAGE_SIDE / scale)) }
    } else if (options.fit) {
      clip = await this.evaluate<Box>(`(() => {
        const box = document.querySelector(${JSON.stringify(options.fit)}).getBoundingClientRect()
        return { x: box.x + scrollX, y: box.y + scrollY, width: Math.ceil(box.width), height: Math.ceil(box.height) }
      })()`)
    }
    const { data } = await this.send<{ data: string }>('Page.captureScreenshot', {
      format: 'png',
      ...(clip ? { clip: { ...clip, scale: 1 }, captureBeyondViewport: true } : {}),
    })
    const png = Buffer.from(data, 'base64')
    // A PNG's size is in its first chunk.
    return { png, width: png.readUInt32BE(16), height: png.readUInt32BE(20) }
  }
}

/** Whether `promise` was done in time. */
async function within(promise: Promise<void>, milliseconds: number): Promise<boolean> {
  let timer: NodeJS.Timeout | undefined
  const late = new Promise<false>((resolve) => (timer = setTimeout(() => resolve(false), milliseconds)))
  const done = await Promise.race([promise.then(() => true as const), late])
  clearTimeout(timer)
  return done
}
