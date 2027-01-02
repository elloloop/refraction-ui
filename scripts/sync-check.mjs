#!/usr/bin/env node
/**
 * Says where the React and the Flutter package differ: components, parts, options, values,
 * defaults and style settings.
 *
 *   node scripts/sync-check.mjs                  everything
 *   node scripts/sync-check.mjs button switch    these components
 *   … --react <catalog.json> --flutter <catalog.json> --accepted <differences.json>
 *
 * It compares the catalogues that building each package leaves in its cli/ folder:
 *   pnpm turbo run build --filter=@refraction-ui/react
 *   node packages/flutter/tool/embed_cli.mjs
 *
 * Exits with 1 when it finds a difference that is not in accepted-differences.json, or when
 * that list accepts one that is not there. docs/component-quality.md says what to do then.
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'
import { parseArgs } from 'node:util'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const COMPARISON = path.join(root, 'packages/cli/dist/sync.js')
const ACCEPTED = path.join(root, 'packages/cli/src/catalog/accepted-differences.json')

function stop(message) {
  console.error(message)
  process.exit(2)
}

function options() {
  try {
    return parseArgs({
      allowPositionals: true,
      options: {
        react: { type: 'string', default: path.join(root, 'packages/react-meta/cli/catalog.json') },
        flutter: { type: 'string', default: path.join(root, 'packages/flutter/cli/catalog.json') },
        accepted: { type: 'string', default: ACCEPTED },
      },
    })
  } catch (error) {
    return stop(error.message)
  }
}

const { values, positionals: wanted } = options()
for (const [file, build] of [
  [COMPARISON, 'pnpm --filter @refraction-ui/cli... build'],
  [values.react, 'pnpm turbo run build --filter=@refraction-ui/react'],
  [values.flutter, 'node packages/flutter/tool/embed_cli.mjs'],
]) {
  if (!fs.existsSync(file)) stop(`${path.relative(process.cwd(), file)} is not there. Make it with: ${build}`)
}

const { compareFrameworks, describe, reportedAs, settle } = await import(pathToFileURL(COMPARISON).href)
const read = (file) => JSON.parse(fs.readFileSync(file, 'utf8'))
const [react, flutter] = [read(values.react), read(values.flutter)]

const ids = wanted.map((name) => reportedAs(name, react, flutter))
const unknown = wanted.filter((name, index) => !ids[index])
if (unknown.length) stop(`Neither package has a component called ${unknown.join(', ')}.`)

const isWanted = ({ component }) => !ids.length || ids.includes(component)
const settled = settle(compareFrameworks(react, flutter).filter(isWanted), read(values.accepted).filter(isWanted))
// Not process.exit: a pipe takes a long list piece by piece, and would lose the rest of it.
process.exitCode = settled.open.length || settled.stale.length ? 1 : 0
console.log(describe(settled))
