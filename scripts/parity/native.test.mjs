/** The parts of native.mjs that need no device: node --test scripts/parity/native.test.mjs */
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { SMALLEST, keyboardProblem, newestImage, newestPhone, sameThings, smallTargets, snapshot, unnamedTargets, unsafe, worksByTouch } from './checks.mjs'

const screen = { width: 400, height: 800, top: 50, bottom: 30, left: 0, right: 0, keyboard: 300 }
const node = (more) => ({
  x: 20, y: 100, w: 100, h: 50, role: 'none', label: '', value: '', hint: '', tooltip: '', headingLevel: 0,
  button: false, link: false, textField: false, slider: false, header: false, image: false, hidden: false, exclusive: false,
  checked: 'none', toggled: 'none', enabled: 'none', selected: 'none', expanded: 'none', pressable: false,
  ...more,
})
const button = (more) => node({ button: true, pressable: true, label: 'Save', ...more })

test('writes the names as a web page gives them', () => {
  const nodes = [
    button({ enabled: 'isFalse' }),
    node({ header: true, headingLevel: 2, label: 'Edit\nprofile' }),
    node({ checked: 'isTrue', exclusive: true, label: 'Daily' }),
    node({ toggled: 'isFalse', label: 'Alerts' }),
    node({ textField: true, hint: 'Your name' }),
    node({ role: 'alertDialog', label: 'Delete?' }),
    node({ label: 'Gone', hidden: true }),
    node({}),
  ]
  assert.equal(snapshot(nodes), ['- button "Save" [disabled]', '- heading "Edit profile" [level=2]', '- radio "Daily" [checked]', '- switch "Alerts"', '- textbox "Your name"', '- alertdialog "Delete?"'].join('\n'))
})

test('a touch target has at least 44 points on iOS and 48 on Android', () => {
  const nodes = [button({ h: 46 })]
  assert.deepEqual(smallTargets(nodes, screen, SMALLEST.ios), [])
  assert.match(smallTargets(nodes, screen, SMALLEST.android)[0], /smaller than 48: button "Save"/)
})

test('a disabled, hidden or whole screen thing is no touch target', () => {
  const nodes = [button({ h: 20, enabled: 'isFalse' }), button({ h: 20, hidden: true }), button({ w: 400, h: 800, label: '' })]
  assert.deepEqual(smallTargets(nodes, screen, 48), [])
  assert.deepEqual(unnamedTargets(nodes, screen), [])
})

test('says which thing to press has no name', () => {
  assert.match(unnamedTargets([button({ label: '' })], screen)[0], /no name for the button 100×50/)
})

test('finds what lies under the status bar and the home indicator', () => {
  assert.match(unsafe([button({ y: 10 })], screen)[0], /at the top/)
  assert.match(unsafe([node({ label: 'Note', y: 740 })], screen)[0], /at the bottom/)
  assert.deepEqual(unsafe([button({}), node({ role: 'dialog', label: 'Sheet', y: 700, h: 100 })], screen), [])
})

test('the focused field has to stay above the keyboard', () => {
  const field = { x: 0, y: 440, w: 200, h: 40 }
  assert.equal(keyboardProblem('Name', field, screen), undefined)
  assert.match(keyboardProblem('Name', { ...field, y: 480 }, screen), /covers/)
  assert.match(keyboardProblem('Name', null, screen), /does not focus/)
  assert.match(keyboardProblem('Name', field, { ...screen, keyboard: 0 }), /no on-screen keyboard/)
})

test('an overlay is closed when the same things are there again, whatever their state', () => {
  assert.ok(sameThings('- button "Open"', '- button "Open" [selected]'))
  assert.ok(!sameThings('- button "Open"', '- button "Open"\n- dialog "Sure?"'))
})

test('leaves out the states that need a pointer resting over a thing', () => {
  assert.equal(worksByTouch([['hover', 'button', 'Save']]), false)
  assert.equal(worksByTouch([['click', 'button', 'Save']]), true)
})

test('takes the newest phone image and the newest plain iPhone', () => {
  const images = [
    { platform: 'android-30', tag: 'android-wear', abi: 'arm64-v8a' },
    { platform: 'android-34', tag: 'google_apis_playstore', abi: 'arm64-v8a' },
    { platform: 'android-34', tag: 'google_apis', abi: 'arm64-v8a' },
  ]
  assert.equal(newestImage(images, 'arm64-v8a'), 'system-images;android-34;google_apis;arm64-v8a')
  assert.throws(() => newestImage(images, 'x86_64'), /No Android system image/)
  const type = (name) => ({ name, identifier: name })
  const runtime = (version, names) => ({ version, platform: 'iOS', isAvailable: true, identifier: version, supportedDeviceTypes: names.map(type) })
  assert.deepEqual(newestPhone([runtime('26.4', ['iPhone 16']), runtime('27.0', ['iPhone 17 Pro', 'iPhone 16', 'iPhone 17'])]), { runtime: '27.0', type: 'iPhone 17' })
})
