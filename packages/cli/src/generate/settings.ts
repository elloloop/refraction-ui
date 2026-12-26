import { codeIn } from './reads.js'

/** What every custom property of the library starts with. */
const SETTING = /variable:\s*['"](--rfr-[\w-]+)['"]/g

/** The custom properties a component can be styled with: those that its token contract declares. */
export function settingsOf(dirs: string[]): string[] {
  return [...new Set(dirs.flatMap(codeIn).flatMap((text) => [...text.matchAll(SETTING)].map(([, name]) => name)))].sort()
}
