import { describe, it, expect } from 'vitest'
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join, relative, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import postcss from 'postcss'
import tailwind from '@tailwindcss/postcss'

const packageDir = join(dirname(fileURLToPath(import.meta.url)), '..')
const published = join(packageDir, 'dist/styles.css')
const styles = readFileSync(published, 'utf8')
const sheet = join(packageDir, 'dist/fonts/fonts.css')
const fonts = readFileSync(sheet, 'utf8')
const faces = [...fonts.matchAll(/@font-face\s*\{([^}]*)\}/g)].map(([, body]) => ({
  family: /font-family:\s*'([^']+)'/.exec(body)![1],
  style: /font-style:\s*(\w+)/.exec(body)![1],
  url: /url\('([^']+)'\)/.exec(body)![1],
  body,
}))

describe('the fonts of the published stylesheet', () => {
  it('are found by the page that the preview command draws', () => {
    const preview = join(packageDir, 'cli/preview/preview.css')
    const urls = [...readFileSync(preview, 'utf8').matchAll(/url\(["']?([^"')]+\.woff2)/g)].map(([, url]) => url)
    expect(urls.length).toBeGreaterThan(0)
    for (const url of urls) expect(existsSync(resolve(dirname(preview), url)), url).toBe(true)
  })

  it('are all in the package, under relative addresses', () => {
    expect(styles).toContain("@import './fonts/fonts.css';")
    const { exports } = JSON.parse(readFileSync(join(packageDir, 'package.json'), 'utf8'))
    expect(join(packageDir, exports['./fonts.css'])).toBe(sheet)
    expect(faces.length).toBeGreaterThan(0)
    for (const { url, body } of faces) {
      expect(url).toMatch(/^\.\/[\w-]+\.woff2$/)
      expect(existsSync(resolve(dirname(sheet), url)), url).toBe(true)
      expect(body).toContain('font-display: swap')
      expect(body).toContain('font-weight: 300 700')
      expect(body).toContain('unicode-range: U+')
    }
    expect(styles + fonts).not.toMatch(/url\(\s*['"]?(https?:)?\/\//)
    const { files } = JSON.parse(readFileSync(join(packageDir, 'package.json'), 'utf8'))
    expect(files).toEqual(expect.arrayContaining(['dist', 'NOTICE']))
    for (const name of ['inter', 'jetbrains-mono']) {
      expect(existsSync(join(packageDir, `dist/fonts/OFL-${name}.txt`))).toBe(true)
    }
  })

  it('are the first that the variables name', () => {
    for (const [name, family] of [['sans', 'Inter'], ['heading', 'Inter'], ['mono', 'JetBrains Mono']]) {
      expect(styles).toContain(`--font-${name}: '${family}',`)
    }
    expect(new Set(faces.map((face) => `${face.family} ${face.style}`))).toEqual(
      new Set(['Inter normal', 'Inter italic', 'JetBrains Mono normal']),
    )
  })

  it('give code the signs that its own font lacks before the system does', () => {
    expect(styles).toContain("--font-mono: 'JetBrains Mono', 'Inter', ")
  })

  it('are still found from a stylesheet of an app that imports this one', async () => {
    const app = mkdtempSync(join(tmpdir(), 'fonts-'))
    try {
      const from = join(app, 'app.css')
      writeFileSync(from, `@import '${relative(app, published)}';\n`)
      const { css } = await postcss([tailwind({ base: app })]).process(readFileSync(from, 'utf8'), { from })
      const urls = [...css.matchAll(/url\(['"]?([^'")]+\.woff2)/g)].map(([, url]) => url)
      expect(urls).toHaveLength(faces.length)
      for (const url of urls) expect(existsSync(resolve(app, url)), url).toBe(true)
    } finally {
      rmSync(app, { recursive: true, force: true })
    }
  })
})
