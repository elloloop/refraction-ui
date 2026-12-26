import { describe, it, expect } from 'vitest'
import { readdirSync, readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import * as MetaExports from '../src/index.js'
import * as FormExports from '../src/form.js'
import * as ThemeExports from '../src/theme.js'

const testDir = dirname(fileURLToPath(import.meta.url))

function listDeclarationFiles(dir: string): string[] {
  const files: string[] = []

  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name)

    if (entry.isDirectory()) {
      files.push(...listDeclarationFiles(path))
      continue
    }

    if (entry.name.endsWith('.d.ts') || entry.name.endsWith('.d.cts')) {
      files.push(path)
    }
  }

  return files
}

describe('@refraction-ui/react (meta package)', () => {
  it('exports Button from react-button', () => {
    expect(MetaExports.Button).toBeDefined()
  })

  it('exports buttonVariants from react-button', () => {
    expect(MetaExports.buttonVariants).toBeDefined()
  })

  it('exports Input from react-input', () => {
    expect(MetaExports.Input).toBeDefined()
  })

  it('exports Textarea from react-textarea', () => {
    expect(MetaExports.Textarea).toBeDefined()
  })

  it('exports Dialog compound components from react-dialog', () => {
    expect(MetaExports.Dialog).toBeDefined()
    expect(MetaExports.DialogTrigger).toBeDefined()
    expect(MetaExports.DialogContent).toBeDefined()
    expect(MetaExports.DialogClose).toBeDefined()
  })

  it('exposes ThemeProvider via @refraction-ui/react/theme subpath', () => {
    expect(ThemeExports.ThemeProvider).toBeDefined()
  })

  it('exposes useTheme hook via @refraction-ui/react/theme subpath', () => {
    expect(ThemeExports.useTheme).toBeDefined()
    expect(typeof ThemeExports.useTheme).toBe('function')
  })

  it('does NOT export ThemeProvider from main entry (opt-in only)', () => {
    expect((MetaExports as Record<string, unknown>).ThemeProvider).toBeUndefined()
  })

  it('does NOT export RHF-backed Form from main entry (opt-in only)', () => {
    expect((MetaExports as Record<string, unknown>).Form).toBeUndefined()
    expect((MetaExports as Record<string, unknown>).useForm).toBeUndefined()
  })

  it('exposes RHF-backed Form via @refraction-ui/react/form subpath', () => {
    expect(FormExports.Form).toBeDefined()
    expect(FormExports.FormField).toBeDefined()
    expect(FormExports.useForm).toBeDefined()
  })

  it('exports Sheet compound components from react-sheet', () => {
    expect(MetaExports.Sheet).toBeDefined()
    expect(MetaExports.SheetTrigger).toBeDefined()
    expect(MetaExports.SheetContent).toBeDefined()
    expect(MetaExports.SheetClose).toBeDefined()
  })

  it('exports Tabs compound components from react-tabs', () => {
    expect(MetaExports.Tabs).toBeDefined()
    expect(MetaExports.TabsList).toBeDefined()
    expect(MetaExports.TabsTrigger).toBeDefined()
    expect(MetaExports.TabsContent).toBeDefined()
  })

  it('exports Toast components from react-toast', () => {
    expect(MetaExports.ToastProvider).toBeDefined()
    expect(MetaExports.useToast).toBeDefined()
    expect(MetaExports.Toast).toBeDefined()
    expect(MetaExports.Toaster).toBeDefined()
  })

  it('exports DatePicker and the presets it takes from react-date-picker', () => {
    expect(MetaExports.DatePicker).toBeDefined()
    expect(MetaExports.createDefaultDatePresets().map((preset) => preset.id)).toEqual([
      'today',
      'tomorrow',
      'next-week',
    ])
    expect(MetaExports.DEFAULT_DATE_PRESETS_LABEL).toBe('Date shortcuts')
  })

  it('exports Sidebar from react-sidebar', () => {
    expect(MetaExports.Sidebar).toBeDefined()
  })

  it('exports SlideViewer from react-slide-viewer', () => {
    expect(MetaExports.SlideViewer).toBeDefined()
  })

  it('exports LanguageSelector from react-language-selector', () => {
    expect(MetaExports.LanguageSelector).toBeDefined()
  })

  it('exports VersionSelector from react-version-selector', () => {
    expect(MetaExports.VersionSelector).toBeDefined()
  })

  it('provides renamed aliases for conflicting exports', () => {
    // progressBarVariants from react-progress-display (original)
    expect(MetaExports.progressBarVariants).toBeDefined()
    // progressBarVariants from react-slide-viewer (renamed)
    expect(MetaExports.slideViewerProgressBarVariants).toBeDefined()
    // optionVariants from react-language-selector (original)
    expect(MetaExports.optionVariants).toBeDefined()
    // optionVariants from react-version-selector (renamed)
    expect(MetaExports.versionSelectorOptionVariants).toBeDefined()
  })

  it('exports a large number of symbols (sanity check)', () => {
    const exportedKeys = Object.keys(MetaExports)
    // With 39 active packages, we should have many exports
    expect(exportedKeys.length).toBeGreaterThan(30)
  })

  it('does not leak react-hook-form or private re-export specifiers from the built root entry', () => {
    const distDir = join(testDir, '..', 'dist')
    const rootJs = readFileSync(join(distDir, 'index.js'), 'utf8')
    const rootTypes = readFileSync(join(distDir, 'index.d.ts'), 'utf8')

    expect(rootJs).not.toContain('react-hook-form')
    expect(rootJs).not.toContain('@monaco-editor/react')
    expect(rootTypes).not.toContain('react-hook-form')
    expect(rootTypes).not.toMatch(/from ['"]@refraction-ui\//)
  })

  it('names every export of a client entry, which Next.js needs to read it from a server component', () => {
    const distDir = join(testDir, '..', 'dist')
    const unnamed = ['index.js', 'theme.js', 'form.js'].filter((file) =>
      /^export \*/m.test(readFileSync(join(distDir, file), 'utf8')),
    )
    expect(unnamed).toEqual([])
  })

  it('exports the same names from the built entry as from its source', async () => {
    const built = await import(join(testDir, '..', 'dist', 'index.js'))
    expect(Object.keys(built).sort()).toEqual(Object.keys(MetaExports).sort())
  }, 60_000)

  it('ships no JS import of an unpublished @refraction-ui/* package', () => {
    // Only the metas are on npm; every other workspace package is private,
    // so a built module that still imports one fails to resolve for every
    // consumer (0.23.0 shipped `export { cn, cva } from '@refraction-ui/shared'`).
    const distDir = join(testDir, '..', 'dist')
    const jsFiles = readdirSync(distDir).filter((f) => /\.(c?js)$/.test(f))
    const leaking = jsFiles.filter((f) =>
      /(?:from|import|require)\s*\(?\s*['"]@refraction-ui\//.test(readFileSync(join(distDir, f), 'utf8'))
    )

    expect(jsFiles.length).toBeGreaterThan(100)
    expect(leaking).toEqual([])
  })

  it('keeps react-hook-form isolated to the built form subpath', () => {
    const distDir = join(testDir, '..', 'dist')
    const formJs = readFileSync(join(distDir, 'form.js'), 'utf8')
    const formTypes = readFileSync(join(distDir, 'form.d.ts'), 'utf8')
    const internalFormTypes = readFileSync(
      join(distDir, 'internal', 'react-form', 'index.d.ts'),
      'utf8'
    )

    expect(formJs).toContain('react-hook-form')
    expect(formTypes).not.toContain('react-hook-form')
    expect(internalFormTypes).toContain('react-hook-form')
    expect(formTypes).not.toMatch(/from ['"]@refraction-ui\//)
  })

  it('ships embedded declarations instead of public references to private packages', () => {
    const distDir = join(testDir, '..', 'dist')
    const declarationText = listDeclarationFiles(distDir)
      .map((file) => readFileSync(file, 'utf8'))
      .join('\n')

    expect(declarationText).not.toMatch(/from ['"]@refraction-ui\//)
    expect(declarationText).not.toMatch(/import\(['"]@refraction-ui\//)
  })

  // RSC regression guard. Every published JS entry re-exports React
  // providers/hooks (createContext, useContext, …); without a leading
  // `"use client"` directive, importing `@refraction-ui/react` from a
  // Next.js App Router Server Component (e.g. a Provider in app/layout.tsx)
  // fails `next build`. tsup strips both a source directive and an esbuild
  // banner here (esbuild drops it when bundling; `treeshake` removes a
  // banner expression) — scripts/ensure-use-client.mjs restores it
  // post-build. This locks that in.
  it.each([
    'index.js',
    'index.cjs',
    'theme.js',
    'theme.cjs',
    'form.js',
    'form.cjs',
  ])('built entry %s starts with the RSC "use client" directive', (entry) => {
    const code = readFileSync(join(testDir, '..', 'dist', entry), 'utf8')
    // Must be the module's directive prologue: the very first statement,
    // before any import/expression. Allow either quote style + optional ;.
    expect(code).toMatch(/^﻿?\s*(['"])use client\1\s*;?/)
    // Not double-prepended (post-build step must be idempotent). Checked at
    // the prologue only — a "use client" string literal may legitimately
    // appear elsewhere inside the ~1.5 MB bundled code.
    expect(code).not.toMatch(
      /^﻿?\s*(['"])use client\1\s*;?\s*(['"])use client\2\s*;?/,
    )
  })

  it('marks every expression dynamic import as bundler-ignored (no "Critical dependency" warning)', () => {
    // Optional peers (analytics/telemetry SDKs) are loaded with import(variable).
    // Without a webpackIgnore hint, webpack/Next warn "Critical dependency: the
    // request of a dependency is an expression" for every consumer that imports
    // anything from the meta.
    const distDir = join(testDir, '..', 'dist')
    const offenders: string[] = []
    for (const file of readdirSync(distDir).filter((f) => f.endsWith('.js'))) {
      const js = readFileSync(join(distDir, file), 'utf8')
      for (const m of js.matchAll(/import\(((?:\s*\/\*[^*]*\*+(?:[^/*][^*]*\*+)*\/)*)\s*([A-Za-z_$][\w$]*)\s*\)/g)) {
        if (!m[1].includes('webpackIgnore: true')) offenders.push(`${file}: import(${m[2]})`)
      }
    }
    expect(offenders).toEqual([])
  })
})

describe('the refraction command', () => {
  const packageDir = join(testDir, '..')
  const read = (path: string) => readFileSync(join(packageDir, path), 'utf8')

  it('is where package.json says, and is published', () => {
    const { bin, files } = JSON.parse(read('package.json'))
    expect(read(bin.refraction)).toMatch(/^#!\/usr\/bin\/env node/)
    expect(files).toContain('cli')
  })

  it('has a catalogue of exactly what the package exports', () => {
    const catalog = JSON.parse(read('cli/catalog.json'))
    const listed = Object.entries<string[]>(catalog.exports)
    const from = (entry: string) => listed.filter(([, places]) => places.includes(entry)).map(([name]) => name).sort()
    expect(catalog.version).toBe(JSON.parse(read('package.json')).version)
    expect(from('@refraction-ui/react')).toEqual(Object.keys(MetaExports).sort())
    expect(from('@refraction-ui/react/theme')).toEqual(Object.keys(ThemeExports).sort())
  })

  it('can draw every example the catalogue lists', () => {
    const catalog = JSON.parse(read('cli/catalog.json'))
    const bundle = read('cli/preview/preview.js')
    const ids = catalog.components.filter((component: { examples: unknown[] }) => component.examples.length).map((component: { id: string }) => component.id)
    expect(ids.length).toBeGreaterThan(100)
    expect(ids.filter((id: string) => !bundle.includes(id))).toEqual([])
  })
})
