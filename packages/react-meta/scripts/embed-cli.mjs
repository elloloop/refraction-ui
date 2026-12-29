#!/usr/bin/env node
/**
 * Puts the `refraction` command, this version's catalogue and the preview page into `cli/`.
 * Runs last: the catalogue is read from the declarations the earlier steps leave in `dist`.
 */
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import tailwind from '@tailwindcss/postcss'
import postcss from 'postcss'
import { embedCli, pageFolder } from '@refraction-ui/cli/embed'
import { colors } from '@refraction-ui/tailwind-config'

const packageDir = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const packagesDir = resolve(packageDir, '..')
const docsSite = resolve(packageDir, '../../docs-site')
const docsDir = join(docsSite, 'src/app/components')
const { name, version } = JSON.parse(readFileSync(join(packageDir, 'package.json'), 'utf8'))
const requireFromMeta = createRequire(join(packageDir, 'package.json'))
// esbuild is not a dependency of this package; borrow tsup's.
const esbuild = createRequire(requireFromMeta.resolve('tsup'))('esbuild')

const catalog = embedCli({
  packageDir,
  framework: 'react',
  package: name,
  version,
  entries: {
    [name]: join(packageDir, 'dist/index.d.ts'),
    [`${name}/theme`]: join(packageDir, 'dist/theme.d.ts'),
    [`${name}/form`]: join(packageDir, 'dist/form.d.ts'),
  },
  docsDir,
  docsUrl: 'https://elloloop.github.io/refraction-ui',
  stylesheet: join(packageDir, 'src/styles.css'),
  colors,
  // Each component is a private package and, under the same name, its headless core.
  codeOf: (origin) => [join(packagesDir, origin, 'src'), join(packagesDir, origin.replace(/^react-/, ''), 'src')],
  guidesDir: join(packagesDir, 'cli/guides'),
  layoutsDir: join(docsSite, 'src/app/layouts'),
})

const withExamples = catalog.components.filter((component) => component.examples.length)
const examplesModule = [
  ...withExamples.map(({ id }, index) => `import * as e${index} from ${JSON.stringify(join(docsDir, pageFolder(id), 'examples'))}`),
  `export const examples = { ${withExamples.map(({ id }, index) => `${JSON.stringify(id)}: e${index}`).join(', ')} }`,
].join('\n')

/** An example may import this package itself. Its source is in the page already; its build would be a second copy. */
const OWN_ENTRY = /^@refraction-ui\/react(?:\/(theme|form))?$/

const previewDir = join(packageDir, 'preview')
const output = join(packageDir, 'cli/preview')
mkdirSync(output, { recursive: true })

await esbuild.build({
  entryPoints: [join(previewDir, 'preview.tsx')],
  outfile: join(output, 'preview.js'),
  bundle: true,
  format: 'iife',
  globalName: 'RefractionPreview',
  platform: 'browser',
  target: 'es2022',
  jsx: 'automatic',
  minify: true,
  logLevel: 'warning',
  define: { 'process.env.NODE_ENV': '"production"' },
  // The examples resolve React from the docs site; two copies would break every hook.
  alias: Object.fromEntries(['react', 'react-dom'].map((dependency) => [dependency, dirname(requireFromMeta.resolve(`${dependency}/package.json`))])),
  plugins: [
    {
      name: 'examples',
      setup(build) {
        build.onResolve({ filter: /^virtual:examples$/ }, ({ path }) => ({ path, namespace: 'examples' }))
        build.onResolve({ filter: OWN_ENTRY }, ({ path }) => ({ path: join(packageDir, 'src', `${OWN_ENTRY.exec(path)[1] ?? 'index'}.ts`) }))
        build.onLoad({ filter: /.*/, namespace: 'examples' }, () => ({ contents: examplesModule, resolveDir: docsSite }))
      },
    },
  ],
})

const stylesheet = join(previewDir, 'preview.css')
const { css } = await postcss([tailwind({ optimize: { minify: true } })]).process(readFileSync(stylesheet, 'utf8'), { from: stylesheet })
// The build rewrites the fonts' addresses as far as the source folder; the preview is published two
// folders from where the fonts are.
writeFileSync(join(output, 'preview.css'), css.replaceAll('url(../src/fonts/', 'url(../../dist/fonts/'))

for (const file of ['catalog.json', 'refraction.js', 'skills', 'templates', 'preview/preview.js', 'preview/preview.css']) {
  if (!existsSync(join(packageDir, 'cli', file))) throw new Error(`[embed-cli] cli/${file} was not written`)
}
console.log(`[embed-cli] ${catalog.components.length} components, ${withExamples.length} with examples, and ${catalog.guides.length} guides`)
