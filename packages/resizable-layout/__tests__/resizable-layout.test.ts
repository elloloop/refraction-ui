import { afterEach, describe, it, expect, vi } from 'vitest'
import { createResizableLayout } from '../src/resizable-layout.js'
import { resizableLayoutVariants, resizableDividerVariants } from '../src/resizable-layout.styles.js'

describe('createResizableLayout', () => {
  it('defaults to two equal panes', () => {
    const api = createResizableLayout()
    expect(api.sizes).toEqual([50, 50])
  })

  it('accepts custom default sizes', () => {
    const api = createResizableLayout({ defaultSizes: [30, 70] })
    expect(api.sizes).toEqual([30, 70])
  })

  it('accepts three panes', () => {
    const api = createResizableLayout({ defaultSizes: [25, 50, 25] })
    expect(api.sizes).toEqual([25, 50, 25])
  })

  it('defaults to horizontal orientation', () => {
    const api = createResizableLayout()
    expect(api.orientation).toBe('horizontal')
  })

  it('accepts vertical orientation', () => {
    const api = createResizableLayout({ orientation: 'vertical' })
    expect(api.orientation).toBe('vertical')
  })

  describe('with the keyboard', () => {
    it('steps a divider along the layout and stops at its limits', () => {
      const api = createResizableLayout({ defaultSizes: [40, 60], minSizes: [30, 20], maxSizes: [90, 100] })
      expect(api.resizeWithKey(0, { key: 'ArrowRight' })).toBe(true)
      expect(api.sizes).toEqual([45, 55])
      for (let i = 0; i < 5; i++) api.resizeWithKey(0, { key: 'ArrowLeft' })
      expect(api.sizes).toEqual([30, 70])
      api.resizeWithKey(0, { key: 'End' })
      expect(api.sizes).toEqual([80, 20])
      api.resizeWithKey(0, { key: 'Home' })
      expect(api.sizes).toEqual([30, 70])
    })

    it('follows the direction of the layout and of the writing', () => {
      const upright = createResizableLayout({ orientation: 'vertical' })
      expect(upright.resizeWithKey(0, { key: 'ArrowRight' })).toBe(false)
      upright.resizeWithKey(0, { key: 'ArrowDown' })
      expect(upright.sizes).toEqual([55, 45])
      const rtl = createResizableLayout()
      rtl.resizeWithKey(0, { key: 'ArrowRight' }, true)
      expect(rtl.sizes).toEqual([45, 55])
    })

    it('leaves the keys of the browser and of other elements alone', () => {
      const api = createResizableLayout()
      expect(api.resizeWithKey(0, { key: 'ArrowLeft', altKey: true })).toBe(false)
      expect(api.resizeWithKey(0, { key: 'Tab' })).toBe(false)
      expect(api.resizeWithKey(1, { key: 'ArrowLeft' })).toBe(false)
      expect(api.sizes).toEqual([50, 50])
    })

    it('tells where a divider stands and how far it goes', () => {
      const api = createResizableLayout({ defaultSizes: [25, 50, 25], minSizes: [10, 20, 0], maxSizes: [100, 60] })
      expect(api.getDividerAriaProps(0)).toEqual({
        role: 'separator',
        'aria-orientation': 'vertical',
        'aria-valuenow': 25,
        'aria-valuemin': 15,
        'aria-valuemax': 55,
      })
      api.resizeWithKey(0, { key: 'ArrowRight' })
      expect(api.getDividerAriaProps(0)['aria-valuenow']).toBe(30)
      expect(api.getDividerAriaProps(2)).toEqual({ role: 'separator', 'aria-orientation': 'vertical' })
    })
  })

  describe('resize operations', () => {
    it('resizes two panes by a positive delta', () => {
      const api = createResizableLayout({ defaultSizes: [50, 50] })
      api.startResize(0)
      api.onResize(10)
      expect(api.sizes[0]).toBe(60)
      expect(api.sizes[1]).toBe(40)
      api.endResize()
    })

    it('resizes two panes by a negative delta', () => {
      const api = createResizableLayout({ defaultSizes: [50, 50] })
      api.startResize(0)
      api.onResize(-20)
      expect(api.sizes[0]).toBe(30)
      expect(api.sizes[1]).toBe(70)
      api.endResize()
    })

    it('respects min size constraints', () => {
      const api = createResizableLayout({
        defaultSizes: [50, 50],
        minSizes: [20, 20],
      })
      api.startResize(0)
      api.onResize(-40) // try to shrink pane 0 to 10, below min of 20
      expect(api.sizes[0]).toBe(20)
      expect(api.sizes[1]).toBe(80)
      api.endResize()
    })

    it('respects max size constraints', () => {
      const api = createResizableLayout({
        defaultSizes: [50, 50],
        maxSizes: [70, 70],
      })
      api.startResize(0)
      api.onResize(30) // try to grow pane 0 to 80, above max of 70
      expect(api.sizes[0]).toBe(70)
      expect(api.sizes[1]).toBe(30)
      api.endResize()
    })

    it('respects min size on the adjacent pane', () => {
      const api = createResizableLayout({
        defaultSizes: [50, 50],
        minSizes: [0, 30],
      })
      api.startResize(0)
      api.onResize(30) // try to grow pane 0 to 80, shrinking pane 1 to 20 (below min 30)
      expect(api.sizes[1]).toBe(30)
      expect(api.sizes[0]).toBe(70)
      api.endResize()
    })

    it('no-ops when resize not started', () => {
      const api = createResizableLayout({ defaultSizes: [50, 50] })
      api.onResize(10)
      expect(api.sizes).toEqual([50, 50])
    })

    it('endResize resets and allows new resize', () => {
      const api = createResizableLayout({ defaultSizes: [50, 50] })
      api.startResize(0)
      api.onResize(10)
      api.endResize()
      // Sizes are now [60, 40]
      expect(api.sizes).toEqual([60, 40])

      // Start a new resize from current sizes
      api.startResize(0)
      api.onResize(5)
      expect(api.sizes[0]).toBe(65)
      expect(api.sizes[1]).toBe(35)
      api.endResize()
    })
  })

  describe('getCSSVariables', () => {
    it('generates CSS variables for each pane', () => {
      const api = createResizableLayout({ defaultSizes: [30, 70] })
      const vars = api.getCSSVariables()
      expect(vars['--rfr-pane-0-size']).toBe('30%')
      expect(vars['--rfr-pane-1-size']).toBe('70%')
    })

    it('reflects current sizes after resize', () => {
      const api = createResizableLayout({ defaultSizes: [50, 50] })
      api.startResize(0)
      api.onResize(15)
      api.endResize()

      const vars = api.getCSSVariables()
      expect(vars['--rfr-pane-0-size']).toBe('65%')
      expect(vars['--rfr-pane-1-size']).toBe('35%')
    })

    it('handles three panes', () => {
      const api = createResizableLayout({ defaultSizes: [33, 34, 33] })
      const vars = api.getCSSVariables()
      expect(Object.keys(vars)).toHaveLength(3)
      expect(vars['--rfr-pane-2-size']).toBe('33%')
    })
  })
})

describe('panes in px', () => {
  /** A list of 280px and at least 200px beside whatever is left, in a layout of 1000px. */
  const list = () => {
    const api = createResizableLayout({ panes: [{ defaultSize: '280px', minSize: '200px', maxSize: 50 }, { minSize: '300px' }] })
    expect(api.needsMeasuring).toBe(true)
    return api
  }

  it('keep their px, and the others share the rest', () => {
    const api = createResizableLayout({ panes: [{ defaultSize: '280px', minSize: '200px', maxSize: 50 }, { defaultSize: 30 }, {}] })
    expect(api.sizes).toEqual([280, 30, 70])
    expect(api.getPaneStyle(0)).toEqual({ flexBasis: '280px', flexGrow: 0, flexShrink: 1, minWidth: '200px', maxWidth: '50%' })
    expect(api.getPaneStyle(1)).toEqual({ flexBasis: '0px', flexGrow: 30, flexShrink: 1 })
    expect(api.getCSSVariables()).toEqual({ '--rfr-pane-0-size': '280px', '--rfr-pane-1-size': '30%', '--rfr-pane-2-size': '70%' })
  })

  it('are dragged to a number of px, between limits in px and in percent', () => {
    const api = list()
    api.measure([280, 720])
    api.startResize(0)
    api.onResize(6)
    expect(api.sizes).toEqual([340, 100])
    api.onResize(-20)
    expect(api.sizes).toEqual([200, 100])
    api.onResize(60)
    expect(api.sizes).toEqual([500, 100])
    api.endResize()
  })

  it('say in percent where a divider stands, once they are drawn', () => {
    const api = list()
    expect(api.getDividerAriaProps(0)).toEqual({ role: 'separator', 'aria-orientation': 'vertical' })
    api.measure([280, 720])
    expect(api.getDividerAriaProps(0)).toMatchObject({ 'aria-valuenow': 28, 'aria-valuemin': 20, 'aria-valuemax': 50 })
    api.resizeWithKey(0, { key: 'ArrowRight' })
    expect(api.sizes).toEqual([330, 100])
    expect(api.getDividerAriaProps(0)['aria-valuenow']).toBe(33)
  })

  it('leave no gap where every pane is in px', () => {
    const api = createResizableLayout({ orientation: 'vertical', panes: [{ defaultSize: '100px' }, { defaultSize: '200px', minSize: '50px' }] })
    expect(api.getPaneStyle(0).flexGrow).toBe(0)
    expect(api.getPaneStyle(1)).toEqual({ flexBasis: '200px', flexGrow: 1, flexShrink: 1, minHeight: '50px' })
  })

  it('hold a limit in px in a layout of percentages', () => {
    const api = createResizableLayout({ defaultSizes: [30, 70], minSizes: [20, 20], panes: [{ minSize: '240px' }] })
    expect(api.getPaneStyle(0)).toEqual({ flexBasis: '30%', flexGrow: 30, flexShrink: 1, minWidth: '240px' })
    expect(api.getPaneStyle(1)).toEqual({ flexBasis: '70%', flexGrow: 70, flexShrink: 1 })
    api.measure([300, 700])
    api.resizeWithKey(0, { key: 'Home' })
    expect(api.sizes).toEqual([24, 76])
  })
})

describe('panes that collapse', () => {
  const sidebar = (more = {}) =>
    createResizableLayout({ defaultSizes: [30, 70], minSizes: [20, 20], panes: [{ collapsible: true }], ...more })

  it('close below half of their smallest size, and open again in the same drag', () => {
    const api = sidebar()
    api.startResize(0)
    api.onResize(-18)
    expect([api.sizes, api.collapsed]).toEqual([[20, 80], [false, false]])
    api.onResize(-21)
    expect([api.sizes, api.collapsed]).toEqual([[0, 100], [true, false]])
    api.onResize(-5)
    expect([api.sizes, api.collapsed]).toEqual([[25, 75], [false, false]])
    api.endResize()
  })

  it('close and open with the Enter key, with the size they had', () => {
    const api = sidebar()
    expect(api.resizeWithKey(0, { key: 'Enter' })).toBe(true)
    expect(api.sizes).toEqual([0, 100])
    expect(api.getDividerAriaProps(0)).toMatchObject({ 'aria-valuenow': 0, 'aria-valuemin': 0, 'aria-valuemax': 80 })
    expect(api.getPaneStyle(0)).toEqual({ flexBasis: '0%', flexGrow: 0, flexShrink: 0, visibility: 'hidden' })
    api.resizeWithKey(0, { key: 'Enter' })
    expect(api.sizes).toEqual([30, 70])
    expect(api.getPaneStyle(0)).toEqual({ flexBasis: '30%', flexGrow: 30, flexShrink: 1, visibility: '' })
    expect(api.resizeWithKey(0, { key: 'Enter', repeat: true })).toBe(false)
    expect(api.sizes).toEqual([30, 70])
  })

  it('open with the arrow that leads away from them', () => {
    const api = sidebar({ defaultCollapsed: [true] })
    expect(api.sizes).toEqual([0, 100])
    expect(api.resizeWithKey(0, { key: 'ArrowRight' })).toBe(true)
    expect(api.sizes).toEqual([30, 70])
    const last = createResizableLayout({ defaultSizes: [70, 30], panes: [{}, { collapsible: true }], defaultCollapsed: [false, true] })
    last.resizeWithKey(0, { key: 'ArrowLeft' })
    expect(last.sizes).toEqual([70, 30])
  })

  it('leave the Enter key alone where nothing collapses', () => {
    expect(createResizableLayout().resizeWithKey(0, { key: 'Enter' })).toBe(false)
  })

  it('can leave a strip of px', () => {
    const api = createResizableLayout({ panes: [{ defaultSize: '280px', minSize: '200px', collapsible: true, collapsedSize: '48px' }, {}] })
    api.measure([280, 720])
    api.startResize(0)
    api.onResize(-15)
    expect(api.collapsed).toEqual([false, false])
    api.onResize(-16)
    expect(api.collapsed).toEqual([true, false])
    api.endResize()
    expect(api.getDividerAriaProps(0)).toMatchObject({ 'aria-valuenow': 5, 'aria-valuemin': 5 })
    // The smallest size is no longer in the way, and what is left can still be used.
    expect(api.getPaneStyle(0)).toEqual({ flexBasis: '48px', flexGrow: 0, flexShrink: 0, minWidth: '', visibility: '' })
    expect(api.setCollapsed([false, false])).toBe(true)
    expect(api.sizes).toEqual([280, 100])
    // It says where it stands before the panes are measured again.
    expect(api.getDividerAriaProps(0)['aria-valuenow']).toBe(28)
  })

  it('give their room to the pane beside them, and get it back', () => {
    const api = createResizableLayout({ defaultSizes: [25, 50, 25], panes: [{ collapsible: true }, {}, { collapsible: true }] })
    expect(api.setCollapsed([true, false, true])).toBe(true)
    expect(api.sizes).toEqual([0, 100, 0])
    expect(api.setCollapsed([true, false, true])).toBe(false)
    api.setCollapsed([false, false, false])
    expect(api.sizes).toEqual([25, 50, 25])
    expect(api.toggleCollapsed(1)).toBe(false)
  })
})

describe('persistKey', () => {
  afterEach(() => vi.unstubAllGlobals())

  const remember = () => {
    const stored = new Map<string, string>()
    vi.stubGlobal('localStorage', {
      getItem: (key: string) => stored.get(key) ?? null,
      setItem: (key: string, value: string) => void stored.set(key, value),
    })
    return stored
  }

  it('remembers which panes are closed, and the size they open with', () => {
    remember()
    const props = { persistKey: 'mail', panes: [{ defaultSize: '280px', collapsible: true } as const, {}] }
    createResizableLayout(props).toggleCollapsed(0)
    const again = createResizableLayout(props)
    expect(again.collapsed).toEqual([true, false])
    again.toggleCollapsed(0)
    expect(createResizableLayout(props).sizes).toEqual([280, 100])
  })

  it('does not take percentages for px', () => {
    const stored = remember()
    stored.set('mail', '[30,70]')
    expect(createResizableLayout({ persistKey: 'mail', defaultSizes: [50, 50] }).sizes).toEqual([30, 70])
    expect(createResizableLayout({ persistKey: 'mail', panes: [{ defaultSize: '280px' }, {}] }).sizes).toEqual([280, 100])
    stored.set('mail', 'not a list')
    expect(createResizableLayout({ persistKey: 'mail', defaultSizes: [40, 60] }).sizes).toEqual([40, 60])
  })
})

describe('resizableLayoutVariants', () => {
  it('returns horizontal classes by default', () => {
    const classes = resizableLayoutVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('flex-row')
  })

  it('returns vertical classes', () => {
    const classes = resizableLayoutVariants({ orientation: 'vertical' })
    expect(classes).toContain('flex-col')
  })
})

describe('resizableDividerVariants', () => {
  it('returns col-resize cursor for horizontal', () => {
    const classes = resizableDividerVariants({ orientation: 'horizontal' })
    expect(classes).toContain('cursor-col-resize')
  })

  it('returns row-resize cursor for vertical', () => {
    const classes = resizableDividerVariants({ orientation: 'vertical' })
    expect(classes).toContain('cursor-row-resize')
  })
})
