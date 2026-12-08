import { describe, it, expect } from 'vitest'
import { browserSummary } from '../src/browser-summary.js'

const CHROME_MAC =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
const EDGE_WINDOWS =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36 Edg/131.0.2903.70'
const SAFARI_IPHONE =
  'Mozilla/5.0 (iPhone; CPU iPhone OS 17_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.6 Mobile/15E148 Safari/604.1'
const FIREFOX_LINUX = 'Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0'
const ELECTRON_MAC =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) desktop-app/0.9.0 Chrome/130.0.6723.191 Electron/33.3.1 Safari/537.36'
const CHROME_ANDROID =
  'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36'

describe('browserSummary', () => {
  it('names the family, its major version and the system, never the whole string', () => {
    expect(browserSummary(CHROME_MAC)).toEqual({ name: 'Chrome', version: '131', os: 'macOS', mobile: false })
    expect(browserSummary(FIREFOX_LINUX)).toEqual({ name: 'Firefox', version: '133', os: 'Linux', mobile: false })
  })

  it('tells Edge and a desktop shell from the Chrome they also name', () => {
    expect(browserSummary(EDGE_WINDOWS)).toMatchObject({ name: 'Edge', version: '131', os: 'Windows' })
    expect(browserSummary(ELECTRON_MAC)).toMatchObject({ name: 'Electron', version: '33', os: 'macOS' })
  })

  it('tells a phone, and iOS and Android from the systems they also name', () => {
    expect(browserSummary(SAFARI_IPHONE)).toEqual({ name: 'Safari', version: '17', os: 'iOS', mobile: true })
    expect(browserSummary(CHROME_ANDROID)).toEqual({ name: 'Chrome', version: '131', os: 'Android', mobile: true })
  })

  it('says other for what it does not know', () => {
    expect(browserSummary('curl/8.5.0')).toEqual({ name: 'other', version: '', os: 'other', mobile: false })
  })
})
