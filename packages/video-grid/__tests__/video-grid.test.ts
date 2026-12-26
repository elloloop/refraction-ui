import { describe, it, expect } from 'vitest'
import {
  computeGridColumns,
  bucketByCount,
  createVideoGrid,
  videoGridVariants,
  videoGridRest,
  videoGridSpotlightClass,
  videoGridTokens,
} from '../src/index.js'

describe('computeGridColumns', () => {
  it('returns 1 column for solo participant', () => {
    expect(computeGridColumns(0)).toBe(1)
    expect(computeGridColumns(1)).toBe(1)
  })

  it('returns 2 columns for 2–4 participants', () => {
    expect(computeGridColumns(2)).toBe(2)
    expect(computeGridColumns(3)).toBe(2)
    expect(computeGridColumns(4)).toBe(2)
  })

  it('returns 3 columns for 5–9 participants', () => {
    expect(computeGridColumns(5)).toBe(3)
    expect(computeGridColumns(9)).toBe(3)
  })

  it('returns 4 columns for 10–16 participants', () => {
    expect(computeGridColumns(10)).toBe(4)
    expect(computeGridColumns(16)).toBe(4)
  })

  it('returns 5 columns for 17–25 participants', () => {
    expect(computeGridColumns(17)).toBe(5)
    expect(computeGridColumns(25)).toBe(5)
  })

  it('returns 6 columns for 26+ participants', () => {
    expect(computeGridColumns(26)).toBe(6)
    expect(computeGridColumns(100)).toBe(6)
  })
})

describe('bucketByCount', () => {
  it('labels solo and pair correctly', () => {
    expect(bucketByCount(0)).toBe('solo')
    expect(bucketByCount(1)).toBe('solo')
    expect(bucketByCount(2)).toBe('pair')
  })

  it('labels small meetings (3–9)', () => {
    expect(bucketByCount(3)).toBe('small')
    expect(bucketByCount(9)).toBe('small')
  })

  it('labels medium meetings (10–16)', () => {
    expect(bucketByCount(10)).toBe('medium')
    expect(bucketByCount(16)).toBe('medium')
  })

  it('labels large meetings (17–25)', () => {
    expect(bucketByCount(17)).toBe('large')
    expect(bucketByCount(25)).toBe('large')
  })

  it('labels townhall meetings (26+)', () => {
    expect(bucketByCount(26)).toBe('townhall')
    expect(bucketByCount(200)).toBe('townhall')
  })
})

describe('createVideoGrid', () => {
  it('defaults to role=group and layout=auto', () => {
    const { ariaProps, dataAttributes } = createVideoGrid()
    expect(ariaProps.role).toBe('group')
    expect(dataAttributes['data-layout']).toBe('auto')
  })

  it('reflects the requested layout in data-layout', () => {
    expect(createVideoGrid({ layout: 'grid' }).dataAttributes['data-layout']).toBe('grid')
    expect(createVideoGrid({ layout: 'speaker' }).dataAttributes['data-layout']).toBe('speaker')
  })
})

describe('videoGridVariants', () => {
  it('packs grid rows to the top so 16:9 tiles never overlap the next row', () => {
    expect(videoGridVariants({ layout: 'grid' })).toContain('content-start')
    expect(videoGridVariants({ layout: 'auto' })).toContain('content-start')
  })

  it('scrolls the tiles that a parent with a height has no room for', () => {
    expect(videoGridVariants({ layout: 'grid' })).toContain('overflow-y-auto')
    expect(videoGridVariants({ layout: 'auto' })).toContain('overflow-y-auto')
    expect(videoGridVariants({ layout: 'speaker' })).not.toContain('overflow-y-auto')
  })

  it('stacks the spotlight over the filmstrip in speaker view', () => {
    expect(videoGridVariants({ layout: 'speaker' })).toContain('flex-col')
  })

  it('gives the spotlight a height of its own under a parent that sets none', () => {
    expect(videoGridSpotlightClass).toContain('aspect-video')
    expect(videoGridSpotlightClass).toContain('flex-1')
  })
})

describe('videoGridRest', () => {
  it('leaves full rows where they are', () => {
    for (const count of [0, 1, 2, 4, 6, 9, 12, 25, 30]) {
      expect(videoGridRest(count)).toEqual({ rest: '0', shift: 0 })
    }
  })

  it('moves a short last row to the middle', () => {
    expect(videoGridRest(3)).toEqual({ rest: '1', shift: 0.5 })
    expect(videoGridRest(5)).toEqual({ rest: '2', shift: 0.5 })
    expect(videoGridRest(7)).toEqual({ rest: '1', shift: 1 })
    expect(videoGridRest(11)).toEqual({ rest: '3', shift: 0.5 })
    expect(videoGridRest(31)).toEqual({ rest: '1', shift: 2.5 })
  })

  it('has a class for every number of tiles left over', () => {
    for (const rest of ['1', '2', '3', '4', '5'] as const) {
      expect(videoGridVariants({ rest })).toContain(`[&>:nth-last-child(-n+${rest})]`)
    }
  })
})

describe('videoGridTokens', () => {
  it('lists what a brand can set', () => {
    expect(videoGridTokens.name).toBe('video-grid')
    expect(videoGridTokens.tokens.gap.variable).toBe('--rfr-video-grid-gap')
  })
})
