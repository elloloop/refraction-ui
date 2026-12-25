// @vitest-environment node
import { describe, expect, it } from 'vitest'
import { renderToString } from 'react-dom/server'
import { Snackbar } from '../src/index.js'

describe('Snackbar on the server', () => {
  it('draws nothing there is no document to put it into', () => {
    expect(typeof document).toBe('undefined')
    expect(renderToString(<Snackbar open message="Saved" onClose={() => {}} />)).toBe('')
  })
})
