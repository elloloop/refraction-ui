import { readFileSync } from 'node:fs'
import path from 'node:path'

// The site is built, and served in development, from its own folder.
const read = (...parts: string[]) => readFileSync(path.join(process.cwd(), ...parts), 'utf8').replace(/\r\n/g, '\n')

/** The text of a guide without its fields. scripts/guide-map.mjs has checked both. */
export const textOf = (id: string) =>
  read('../packages/cli/guides', id, 'guide.md').replace(/^---\n[\s\S]*?\n---\n/, '')

/** The code of a layout's screen, as it is copied. */
export const codeOf = (id: string) => ({
  react: read('src/app/layouts', id, 'screen.tsx'),
  flutter: read('../packages/flutter/example/lib/layouts', `${id.replace(/-/g, '_')}.dart`),
})
