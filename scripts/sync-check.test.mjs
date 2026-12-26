import { test } from 'node:test'
import assert from 'node:assert/strict'
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import path from 'node:path'
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const script = fileURLToPath(new URL('./sync-check.mjs', import.meta.url))

const button = (name, ...options) => ({
  id: 'button',
  parts: [{ name, props: options.map((option) => ({ name: option, type: 'string' })) }],
  types: [],
})

/** Runs the check on two packages that have a button and nothing else. */
function check(t, web, flutter, args = [], accepted = []) {
  const folder = mkdtempSync(path.join(tmpdir(), 'refraction-sync-'))
  t.after(() => rmSync(folder, { recursive: true, force: true }))
  const files = { react: web, flutter }
  for (const [name, component] of Object.entries(files)) {
    files[name] = path.join(folder, `${name}.json`)
    if (component) writeFileSync(files[name], JSON.stringify({ components: [component] }))
  }
  const list = path.join(folder, 'accepted.json')
  writeFileSync(list, JSON.stringify(accepted))
  const sources = ['--react', files.react, '--flutter', files.flutter, '--accepted', list]
  return spawnSync(process.execPath, [script, ...sources, ...args], { encoding: 'utf8' })
}

test('two packages with the same options are in sync', (t) => {
  const { status, stdout } = check(t, button('Button', 'tone', 'onClick'), button('RefractionButton', 'tone', 'onPressed'), ['button'])
  assert.equal(stdout, 'React and Flutter are in sync.\n')
  assert.equal(status, 0)
})

test('an option of one side is said in words, and fails', (t) => {
  const { status, stdout } = check(t, button('Button', 'tone'), button('RefractionButton', 'dense'), ['button'])
  assert.equal(stdout, 'button\n  Button.tone is only on the web.\n  RefractionButton.dense is only in Flutter.\n\n2 differences in 1 component.\n')
  assert.equal(status, 1)
})

test('a long list arrives whole', (t) => {
  const options = Array.from({ length: 5000 }, (_, index) => `anOptionThatOnlyTheWebHas${index}`)
  const { status, stdout } = check(t, button('Button', ...options), button('RefractionButton'), ['button'])
  assert.match(stdout, /\n5000 differences in 1 component\.\n$/)
  assert.equal(status, 1)
})

test('a component is found by the name that it has on either side', (t) => {
  const [web, flutter] = [button('LineChart', 'tone'), button('RefractionSeriesLineChart')]
  const chart = check(t, { ...web, id: 'line-chart' }, { ...flutter, id: 'series-line-chart' }, ['series-line-chart'])
  assert.match(chart.stdout, /^line-chart\n {2}LineChart\.tone is only on the web\./)
})

test('an accepted difference that is not there fails', (t) => {
  const accepted = [{ component: 'button', option: 'Button.tone', reason: 'Only the web has it.' }]
  const { status, stdout } = check(t, button('Button'), button('RefractionButton'), [], accepted)
  assert.match(stdout, /^Accepted, and not a difference:\n {2}button: Button\.tone/)
  assert.equal(status, 1)
})

test('it says how to make a catalogue that is not there', (t) => {
  const { status, stderr } = check(t, button('Button'), undefined)
  assert.match(stderr, /flutter\.json is not there\. Make it with: node packages\/flutter\/tool\/embed_cli\.mjs/)
  assert.equal(status, 2)
})

test('it knows no component of another name, and no other option', (t) => {
  const [web, flutter] = [button('Button'), button('RefractionButton')]
  assert.match(check(t, web, flutter, ['buton']).stderr, /called buton\./)
  assert.equal(check(t, web, flutter, ['--all']).status, 2)
})
