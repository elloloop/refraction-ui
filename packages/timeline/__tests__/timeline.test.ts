import { describe, it, expect } from 'vitest'
import {
  createTimeline,
  getTimelineItemAria,
  resolveTimelineItems,
  timelineConnectorVariants,
  timelineDescriptionClass,
  timelineGutterClass,
  timelineItemVariants,
  timelineMarkerVariants,
  timelineTimeClass,
  timelineTitleClass,
  timelineTokens,
} from '../src/index.js'

describe('resolveTimelineItems', () => {
  it('fills missing status with "default"', () => {
    const items = [{ id: '1', title: 'Start' }]
    const resolved = resolveTimelineItems(items)
    expect(resolved[0].status).toBe('default')
  })

  it('preserves explicit status values', () => {
    const items = [
      { id: '1', title: 'Past', status: 'done' as const },
      { id: '2', title: 'Now', status: 'current' as const },
      { id: '3', title: 'Later', status: 'upcoming' as const },
    ]
    const resolved = resolveTimelineItems(items)
    expect(resolved.map((i) => i.status)).toEqual(['done', 'current', 'upcoming'])
  })

  it('fills missing time and description with empty strings', () => {
    const resolved = resolveTimelineItems([{ id: '1', title: 'Event' }])
    expect(resolved[0].time).toBe('')
    expect(resolved[0].description).toBe('')
  })

  it('preserves provided time and description', () => {
    const resolved = resolveTimelineItems([
      { id: '1', title: 'Event', time: '10:00 AM', description: 'Details here' },
    ])
    expect(resolved[0].time).toBe('10:00 AM')
    expect(resolved[0].description).toBe('Details here')
  })

  it('returns an empty array for empty input', () => {
    expect(resolveTimelineItems([])).toEqual([])
  })
})

describe('createTimeline', () => {
  it('defaults to vertical orientation', () => {
    const { ariaProps, dataAttributes } = createTimeline()
    expect(ariaProps.role).toBe('list')
    expect(dataAttributes['data-orientation']).toBe('vertical')
  })

  it('emits horizontal data attribute when orientation is horizontal', () => {
    const { dataAttributes } = createTimeline({ orientation: 'horizontal' })
    expect(dataAttributes['data-orientation']).toBe('horizontal')
  })

  it('always emits role="list"', () => {
    expect(createTimeline({ orientation: 'vertical' }).ariaProps.role).toBe('list')
    expect(createTimeline({ orientation: 'horizontal' }).ariaProps.role).toBe('list')
  })
})

describe('getTimelineItemAria', () => {
  it('returns role="listitem"', () => {
    expect(getTimelineItemAria().role).toBe('listitem')
  })

  it('names the current item, and no other', () => {
    expect(getTimelineItemAria('current')['aria-current']).toBe('step')
    expect(getTimelineItemAria('done')).toEqual({ role: 'listitem' })
    expect(getTimelineItemAria('upcoming')).toEqual({ role: 'listitem' })
  })
})

describe('the look of a timeline', () => {
  const statuses = ['done', 'current', 'upcoming', 'default'] as const
  const orientations = ['vertical', 'horizontal'] as const
  const everyClass = [
    ...statuses.map((status) => timelineMarkerVariants({ status })),
    ...statuses.flatMap((status) => orientations.map((orientation) => timelineConnectorVariants({ orientation, status }))),
    ...orientations.map((orientation) => timelineItemVariants({ orientation })),
    timelineGutterClass,
    timelineTimeClass,
    timelineTitleClass,
    timelineDescriptionClass,
  ].join(' ')

  it('reads every custom property it declares, with the fallback it declares', () => {
    for (const { variable, fallback } of Object.values(timelineTokens.tokens)) {
      expect(everyClass).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })

  it('has less room between marker and text where the text stands below', () => {
    expect(timelineItemVariants({ orientation: 'horizontal' })).toContain('gap-[var(--rfr-timeline-marker-gap,0.625rem)]')
  })

  it('colours the line after an event that is done', () => {
    expect(timelineConnectorVariants({ status: 'done' })).toContain('--rfr-timeline-connector-bg-done')
    expect(timelineConnectorVariants()).not.toContain('--rfr-timeline-connector-bg-done')
  })
})
