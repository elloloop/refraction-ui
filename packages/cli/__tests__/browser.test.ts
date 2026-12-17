import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { createServer, type Server } from 'node:http'
import type { AddressInfo } from 'node:net'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterAll, beforeAll, describe, expect, it } from 'vitest'
import { findBrowser } from '../src/browser/chrome.js'
import { buildTree, findByName, flatten, printTree, type AXNode } from '../src/browser/tree.js'
import { projectTokens } from '../src/commands/preview.js'
import { readUrl, readView } from '../src/commands/browse.js'
import { nodeIo, type Io } from '../src/io.js'
import { assets, folder, installed, refraction, sampleCatalog } from './support.js'

const PAGE = `<!doctype html><title>Test page</title>
<style>:root { color-scheme: light dark } body { margin: 0; height: 2000px } h1 { margin: 0 } #late { display: none }</style>
<main>
  <h1>Settings</h1>
  <button aria-expanded="false" onclick="this.setAttribute('aria-expanded', true); document.getElementById('menu').hidden = false">Open menu</button>
  <div id="menu" hidden><a href="/x">Profile</a></div>
  <label>Name <input value="Ada" required></label>
  <button disabled>Save</button>
  <button style="position: absolute; top: 1500px" onclick="console.error('Broken', 7)">Far away</button>
</main>
<script>setTimeout(() => document.body.insertAdjacentHTML('beforeend', '<p id="ready">Ready</p>'), 200)</script>`

const imageSize = (file: string) => {
  const png = readFileSync(file)
  return [png.readUInt32BE(16), png.readUInt32BE(20)]
}

describe('with a browser', () => {
  // Uses this machine's own environment, because that is where the browser is.
  const io: Partial<Io> = { env: process.env }
  let server: Server
  let address: string
  beforeAll(async () => {
    server = createServer((request, response) => {
      response.setHeader('content-type', 'text/html')
      if (request.url === '/throws') response.end('<script>throw new Error("It broke")</script>')
      else if (request.url === '/') response.end(PAGE)
      else response.writeHead(404).end()
    })
    await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve))
    address = `127.0.0.1:${(server.address() as AddressInfo).port}`
  })
  afterAll(() => server.close())

  it('prints what is on a page', async () => {
    const { code, out } = await refraction(['layout', address], { cwd: folder(), io })
    expect(code).toBe(0)
    expect(out).toMatch(/main @0,\d+ 1280x\d+\n {4}heading "Settings" \[level=1\]/)
    expect(out).toContain('button "Open menu" [expanded=false]')
    expect(out).toMatch(/textbox "Name" value="Ada" \[required\]/)
    expect(out).toContain('button "Save" [disabled]')
    expect(out).not.toContain('Profile')
  })

  it('clicks, also on what is further down, and reports what went wrong', async () => {
    const { json } = await refraction(['layout', address, '--flat', '--json', '--click', 'open menu', '--click', 'Far', '--wait', '#ready'], { cwd: folder(), io })
    const names = json.nodes.map((node: { name?: string }) => node.name)
    expect(names).toContain('Profile')
    expect(names).toContain('Ready')
    expect(json.errors).toEqual(['Broken 7'])
  })

  it('takes a picture of the window, of a phone and of the whole page', async () => {
    const cwd = folder()
    const { json } = await refraction(['screen', address, '-o', 'out/a.png', '--annotate', '--json'], { cwd, io })
    expect(json).toMatchObject({ path: join(cwd, 'out/a.png'), width: 1280, height: 800, errors: [] })
    expect(json.marks.map(({ mark, name }: { mark: number; name: string }) => [mark, name])).toEqual([[1, 'Open menu'], [2, 'Name'], [3, 'Save'], [4, 'Far away']])
    expect(imageSize(json.path)).toEqual([1280, 800])
    await refraction(['screen', address, '-o', 'phone.png', '--device', 'phone'], { cwd, io })
    expect(imageSize(join(cwd, 'phone.png'))).toEqual([780, 1688])
    await refraction(['screen', address, '-o', 'full.png', '--full-page', '--size', '500x400'], { cwd, io })
    expect(imageSize(join(cwd, 'full.png'))).toEqual([500, 2000])
  })

  it('says what it could not open, find or wait for', async () => {
    const run = (...args: string[]) => refraction(['layout', ...args], { cwd: folder(), io })
    expect(await run('127.0.0.1:1')).toMatchObject({ code: 2, err: expect.stringContaining('Check that the app is running') })
    expect(await run(address, '--click', 'Nope')).toMatchObject({ code: 2, err: expect.stringContaining('Nothing to click is called Nope.\nThe page has Open menu, Name, Save, Far away.') })
    expect(await run(address, '--wait', '!')).toMatchObject({ code: 2, err: expect.stringContaining('The page refused') })
    expect((await run(`${address}/throws`)).out).toContain('The page reported an error:\n  Error: It broke')
  })

  it('leaves no files behind', async () => {
    const ours = () => readdirSync(tmpdir()).filter((name) => /^refraction-(browser|preview)/.test(name))
    const before = ours()
    await refraction(['layout', address], { cwd: folder(), io })
    expect(ours().filter((name) => !before.includes(name))).toEqual([])
  })

  it('draws a component with the theme of the project it runs in', async () => {
    const assetsDir = assets()
    const script = `window.RefractionPreview = { draw(drawing) { const box = document.getElementById('refraction-preview'); box.style.cssText = 'width:300px;height:' + (drawing.examples?.length ?? 5) * 10 + 'px'; if (drawing.props?.bad) console.error('Bad prop'); document.title = getComputedStyle(document.documentElement).getPropertyValue('--primary') + '|' + JSON.stringify(drawing) } }`
    const { mkdirSync, writeFileSync } = await import('node:fs')
    mkdirSync(join(assetsDir, 'preview'))
    writeFileSync(join(assetsDir, 'preview/preview.js'), script)
    writeFileSync(join(assetsDir, 'preview/preview.css'), '')
    const cwd = folder({ 'package.json': { dependencies: { '@refraction-ui/react': '2' } }, ...installed(sampleCatalog()), 'a.css': ':root { --primary: 9 }' })
    const draw = (...args: string[]) => refraction(['preview', ...args, '--json', '-o', 'a.png'], { cwd, assetsDir, io })

    expect((await draw('button')).json).toMatchObject({ component: 'button', projectTheme: true, width: 300, height: 20, errors: [] })
    expect((await draw('button', '--example', 'sizes', '--no-project-theme', '--theme', 'dark')).json).toMatchObject({ projectTheme: false, theme: 'dark', height: 10 })
    expect(await draw('Button', '--props', '{"bad":true}', '--text', '</script>')).toMatchObject({ code: 1, json: { height: 50, errors: ['Bad prop'] } })
    expect((await draw('button', '--example', 'nope')).err).toContain('The examples are variants, sizes.')
    expect((await draw('checkbox')).err).toContain('Checkbox has no examples.')
    expect((await draw('button', '--props', '{')).err).toContain('--props is not JSON')
    expect((await draw('button', '--props', '[]')).err).toContain('--props has to be an object.')
    expect((await draw('button', '--props', '{}', '--example', 'sizes')).err).toContain('cannot be used with')
    expect((await refraction(['preview', 'button'], { cwd, io })).err).toContain('Only the React package can draw components.')
  })
})

describe('projectTokens', () => {
  const context = (files: Record<string, string | object>) => ({ io: { ...nodeIo(), cwd: folder(files) }, assetsDir: '' })

  it('keeps the plain token values and drops what only Tailwind understands', () => {
    const css = `/* :root { --x: 0 } */ @theme { --color-a: red } :root { color: red; --a: 1; --b: 2 } .dark { --a: 3 }`
    expect(projectTokens(context({ 'package.json': { dependencies: { '@refraction-ui/react': '2' } }, 'a.css': css }))).toBe(':root { --a: 1; --b: 2 }\n.dark { --a: 3 }')
  })

  it('is nothing outside a project that uses Refraction', () => {
    expect(projectTokens(context({}))).toBe('')
    expect(projectTokens(context({ 'package.json': {}, 'a.css': ':root { --a: 1 }' }))).toBe('')
  })
})

describe('findBrowser', () => {
  const at = (platform: NodeJS.Platform, files: string[], env: (dir: string) => Record<string, string>) => {
    const dir = folder(Object.fromEntries(files.map((file) => [file, ''])))
    const found = findBrowser({ ...nodeIo(), platform, env: env(dir) })
    return found?.slice(dir.length + 1)
  }

  it('takes the one it is told to use, and no other', () => {
    expect(at('linux', ['mine', 'bin/chromium'], (dir) => ({ CHROME_PATH: join(dir, 'mine'), PATH: join(dir, 'bin') }))).toBe('mine')
    expect(at('linux', ['bin/chromium'], (dir) => ({ CHROME_PATH: join(dir, 'gone'), PATH: join(dir, 'bin') }))).toBeUndefined()
  })

  it('looks where each system keeps it, and then at the newest from Playwright', () => {
    expect(at('linux', ['bin/chromium'], (dir) => ({ PATH: join(dir, 'bin'), HOME: dir }))).toBe('bin/chromium')
    const cache = ['chromium-999/chrome-linux/chrome', 'chromium-1200/chrome-linux64/chrome', 'chromium_headless_shell-1300/x']
    expect(at('linux', cache, (dir) => ({ PATH: '', PLAYWRIGHT_BROWSERS_PATH: dir }))).toBe('chromium-1200/chrome-linux64/chrome')
    expect(at('win32', [], (dir) => ({ PROGRAMFILES: dir, HOME: dir }))).toBeUndefined()
  })

  it('tells a person how to get one', async () => {
    const run = (env: Record<string, string>) => refraction(['screen', 'localhost'], { cwd: folder(), io: { env, platform: 'linux' } })
    expect((await run({ PATH: '', HOME: folder() })).err).toContain('none was found.\nInstall Chrome')
    expect((await run({ CHROME_PATH: '/gone' })).err).toContain('CHROME_PATH is /gone, and there is nothing there.')
    expect(existsSync('/gone')).toBe(false)
  })
})

describe('arguments', () => {
  it('reads a view', () => {
    expect(readView({ size: '800x600', theme: 'dark' })).toMatchObject({ width: 800, height: 600, scale: 1, dark: true, mobile: false })
    expect(readView({ device: 'phone', scale: 3 })).toMatchObject({ width: 390, scale: 3, mobile: true })
    expect(() => readView({ device: 'watch' })).toThrow('no device called watch')
    expect(() => readView({ size: '800' })).toThrow('800 is not a size.')
    expect(() => readView({ theme: 'blue' })).toThrow('no theme called blue')
  })

  it('reads an address the way people type one', () => {
    expect(readUrl('localhost:3000/a')).toBe('http://localhost:3000/a')
    expect(readUrl('https://example.com')).toBe('https://example.com')
    expect(() => readUrl('http://')).toThrow('is not an address')
  })
})

describe('the layout tree', () => {
  const node = (nodeId: string, role: string, name = '', extra: Partial<AXNode> = {}): AXNode => ({ nodeId, ignored: false, role: { value: role }, name: { value: name }, ...extra })
  const nodes = [
    node('1', 'main', '', { childIds: ['2', '5', '6'] }),
    node('2', 'generic', '', { parentId: '1', childIds: ['3'] }),
    node('3', 'button', 'Save now', { parentId: '2', childIds: ['4'], backendDOMNodeId: 3, properties: [{ name: 'disabled', value: { value: true } }, { name: 'invalid', value: { value: 'false' } }] }),
    node('4', 'StaticText', 'Save now', { parentId: '3' }),
    node('5', 'checkbox', 'Agree', { parentId: '1', backendDOMNodeId: 5, properties: [{ name: 'checked', value: { value: 'false' } }] }),
    node('6', 'InlineTextBox', 'x', { parentId: '1' }),
  ]
  const boxes = new Map([[3, { x: 1, y: 2, width: 3, height: 4 }], [5, { x: 0, y: 0, width: 1, height: 1 }]])

  it('leaves out what says nothing, unless all of it is wanted', () => {
    expect(printTree(buildTree(nodes, boxes))).toBe('main\n  button "Save now" [disabled] @1,2 3x4\n  checkbox "Agree" [checked=false] @0,0 1x1')
    expect(printTree(buildTree(nodes, boxes, { full: true }))).toContain('generic\n    button "Save now" [disabled] @1,2 3x4\n      text "Save now"')
    expect(flatten(buildTree(nodes, boxes))).toHaveLength(3)
  })

  it('finds the exact name before a part of one', () => {
    const tree = buildTree(nodes, boxes)
    expect(findByName(tree, 'agree')?.role).toBe('checkbox')
    expect(findByName(tree, 'save')?.name).toBe('Save now')
    expect(findByName(tree, 'main')).toBeUndefined()
  })
})
