// @vitest-environment jsdom
import { beforeEach, describe, expect, it } from 'vitest'
import { returnMenuFocus } from '../src/menu-focus.js'

const byId = (id: string) => document.getElementById(id) as HTMLElement

describe('returnMenuFocus', () => {
  beforeEach(() => {
    document.body.innerHTML =
      '<button id="trigger"></button><input id="field"><div role="menu"><button id="item"></button></div>'
  })

  it('goes back from an item of the menu', () => {
    byId('item').focus()
    returnMenuFocus(byId('trigger'))
    expect(document.activeElement).toBe(byId('trigger'))
  })

  it('goes back when nothing has the focus', () => {
    returnMenuFocus(byId('trigger'))
    expect(document.activeElement).toBe(byId('trigger'))
  })

  it('stays where a choice has put it', () => {
    byId('field').focus()
    returnMenuFocus(byId('trigger'))
    expect(document.activeElement).toBe(byId('field'))
  })

  it('does nothing without something to go back to', () => {
    byId('item').focus()
    returnMenuFocus(null)
    expect(document.activeElement).toBe(byId('item'))
  })
})
