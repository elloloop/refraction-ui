import { test } from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const script = fileURLToPath(new URL('./token-check.mjs', import.meta.url))

test('token-check scans flutter_media components cleanly', () => {
  const { status, stdout, stderr } = spawnSync(
    process.execPath,
    [script, 'video-grid', 'video-tile', 'video-player', 'video-stage'],
    { encoding: 'utf8' },
  )
  assert.equal(status, 0, `${stdout}${stderr}`)
  assert.match(stdout, /4 of 4 components clean, 0 finding\(s\)/)
})
