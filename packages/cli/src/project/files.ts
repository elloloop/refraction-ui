import { spawnSync } from 'node:child_process'
import { existsSync, readdirSync } from 'node:fs'
import { join, relative, sep } from 'node:path'

const SKIPPED = new Set(['node_modules', 'dist', 'build', 'out', 'coverage', 'storybook-static', 'vendor', '.dart_tool'])
const GIT_OUTPUT_LIMIT = 256 * 1024 * 1024

export function git(dir: string, args: string[]): string | undefined {
  const run = spawnSync('git', args, { cwd: dir, encoding: 'utf8', maxBuffer: GIT_OUTPUT_LIMIT })
  return run.status === 0 ? run.stdout : undefined
}

/** A project's own files, relative to `dir`: what git would commit, or a plain walk without git. */
export function listFiles(dir: string): string[] {
  const listed = git(dir, ['ls-files', '-z', '--cached', '--others', '--exclude-standard'])
  const files = listed === undefined ? walk(dir, dir) : listed.split('\0').filter((file) => file && existsSync(join(dir, file)))
  return files.filter((file) => !file.split('/').some((part) => SKIPPED.has(part))).sort()
}

function walk(root: string, dir: string): string[] {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const path = join(dir, entry.name)
    if (entry.isDirectory()) return SKIPPED.has(entry.name) || entry.name.startsWith('.') ? [] : walk(root, path)
    return entry.isFile() ? [relative(root, path).split(sep).join('/')] : []
  })
}

/** The lines each file gained since `ref`, or `undefined` for a file that is new. */
export function changedLines(dir: string, ref: string): Map<string, Set<number> | undefined> | undefined {
  const base = git(dir, ['merge-base', ref, 'HEAD'])?.trim()
  if (!base) return undefined
  const diff = git(dir, ['diff', '--unified=0', '--no-color', '--no-ext-diff', '--relative', base, '--', '.']) ?? ''
  const changed = new Map<string, Set<number> | undefined>()
  let lines: Set<number> | undefined
  for (const line of diff.split('\n')) {
    const file = /^\+\+\+ b\/(.+?)\t?$/.exec(line)?.[1]
    if (file) changed.set(file, (lines = new Set()))
    const hunk = /^@@ -\S+ \+(\d+)(?:,(\d+))? @@/.exec(line)
    if (hunk) for (let i = 0; i < Number(hunk[2] ?? 1); i++) lines?.add(Number(hunk[1]) + i)
  }
  const untracked = git(dir, ['ls-files', '-z', '--others', '--exclude-standard']) ?? ''
  for (const file of untracked.split('\0').filter(Boolean)) changed.set(file, undefined)
  return changed
}
