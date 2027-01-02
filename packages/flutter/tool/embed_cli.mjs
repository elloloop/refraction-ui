#!/usr/bin/env node
/**
 * Puts the `refraction` command and this version's catalogue into `cli/`, where
 * `dart run refraction_ui:refraction` finds them. It runs before a version is published,
 * after `pnpm --filter @refraction-ui/cli... build` and `flutter pub get`.
 */
import { execFileSync } from 'node:child_process'
import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { embedFlutterCli } from '../../cli/dist/embed.js'

const packageDir = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const tool = join(packageDir, '../cli/dart/api')
const docsDir = join(packageDir, '../../docs-site/src/app/components')
const guidesDir = join(packageDir, '../cli/guides')
const layoutsDir = join(packageDir, 'example/lib/layouts')
const dart = (args) => execFileSync('dart', args, { cwd: tool, encoding: 'utf8', maxBuffer: 256 * 1024 * 1024, stdio: ['ignore', 'pipe', 'inherit'] })

dart(['pub', 'get'])
// The Dart analyzer reads the package, so the catalogue says what this version really exports.
const api = JSON.parse(dart(['run', 'bin/api.dart', packageDir, '--colors', 'RefractionColors']))
const catalog = embedFlutterCli({ packageDir, api, docsDir, guidesDir, layoutsDir })

// pub leaves out what git ignores, and git ignores cli/ because it is built. A .pubignore
// takes the place of the .gitignore beside it, so it is that file without the one rule.
const BUILT = '/cli/'
const ignored = readFileSync(join(packageDir, '.gitignore'), 'utf8').split('\n')
if (!ignored.includes(BUILT)) throw new Error(`.gitignore no longer has the line ${BUILT}, so tool/embed_cli.mjs has to learn its new rule.`)
writeFileSync(join(packageDir, '.pubignore'), ignored.filter((line) => line !== BUILT).join('\n'))
console.log(`${catalog.package} ${catalog.version}: ${catalog.components.length} components, ${catalog.tokens.length} colours and ${catalog.guides.length} guides are in cli/.`)
