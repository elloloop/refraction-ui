import { describe, it, expect } from 'vitest'
import * as core from '@refraction-ui/logger'
import * as react from '../src/index.js'

describe('the React package’s logger exports', () => {
  it('hands on everything the core exports to run, so an app needs only this package', () => {
    const handedOn = react as Readonly<Record<string, unknown>>
    for (const [name, value] of Object.entries(core)) expect([name, handedOn[name]]).toEqual([name, value])
  })
})
