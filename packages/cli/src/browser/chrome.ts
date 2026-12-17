import { existsSync, readdirSync } from 'node:fs'
import { homedir } from 'node:os'
import { delimiter, join } from 'node:path'
import { CliError, type Io } from '../io.js'

const ON_PATH = ['google-chrome-stable', 'google-chrome', 'chromium', 'chromium-browser', 'chrome', 'microsoft-edge']
const MAC_APPS = ['Google Chrome.app/Contents/MacOS/Google Chrome', 'Chromium.app/Contents/MacOS/Chromium', 'Microsoft Edge.app/Contents/MacOS/Microsoft Edge']
const WINDOWS_APPS = ['Google\\Chrome\\Application\\chrome.exe', 'Microsoft\\Edge\\Application\\msedge.exe']
/** Where the browser is inside one of Playwright's `chromium-<number>` folders. */
const PLAYWRIGHT_BINARIES = [
  'chrome-linux64/chrome',
  'chrome-linux/chrome',
  'chrome-mac-arm64/Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing',
  'chrome-mac-x64/Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing',
  'chrome-mac/Chromium.app/Contents/MacOS/Chromium',
  'chrome-win64/chrome.exe',
  'chrome-win/chrome.exe',
]

/** A Chrome or Chromium on this machine: the one that was named, then an installed one, then Playwright's. */
export function findBrowser(io: Io): string | undefined {
  const named = io.env.CHROME_PATH
  if (named) return existsSync(named) ? named : undefined
  return [...installed(io), ...fromPlaywright(io)].find((path) => existsSync(path))
}

export function requireBrowser(io: Io): string {
  const browser = findBrowser(io)
  if (browser) return browser
  const named = io.env.CHROME_PATH
  throw new CliError(
    named ? `CHROME_PATH is ${named}, and there is nothing there.` : 'This needs Chrome or Chromium, and none was found.',
    'Install Chrome, run `npx playwright install chromium`, or set CHROME_PATH.',
  )
}

function home(io: Io): string {
  return io.env.HOME ?? io.env.USERPROFILE ?? homedir()
}

function installed(io: Io): string[] {
  if (io.platform === 'darwin') return ['/Applications', join(home(io), 'Applications')].flatMap((folder) => MAC_APPS.map((app) => join(folder, app)))
  if (io.platform === 'win32') {
    return [io.env.PROGRAMFILES, io.env['PROGRAMFILES(X86)'], io.env.LOCALAPPDATA].flatMap((folder) => (folder ? WINDOWS_APPS.map((app) => join(folder, app)) : []))
  }
  return (io.env.PATH ?? '').split(delimiter).filter(Boolean).flatMap((folder) => ON_PATH.map((name) => join(folder, name)))
}

function fromPlaywright(io: Io): string[] {
  const cache = { darwin: 'Library/Caches/ms-playwright', win32: 'AppData/Local/ms-playwright' }[io.platform as string] ?? '.cache/ms-playwright'
  const folder = io.env.PLAYWRIGHT_BROWSERS_PATH ?? join(home(io), cache)
  if (!existsSync(folder)) return []
  const newestFirst = readdirSync(folder)
    .filter((name) => /^chromium-\d+$/.test(name))
    .sort((a, b) => b.localeCompare(a, 'en', { numeric: true }))
  return newestFirst.flatMap((name) => PLAYWRIGHT_BINARIES.map((binary) => join(folder, name, binary)))
}
