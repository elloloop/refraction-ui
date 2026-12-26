import { describe, it, expect } from 'vitest'
import { createSkeleton } from '../src/skeleton.js'
import { skeletonTextClass, skeletonTokens, skeletonVariants } from '../src/skeleton.styles.js'

describe('createSkeleton', () => {
  it('returns aria-hidden true by default', () => {
    const api = createSkeleton()
    expect(api.ariaProps['aria-hidden']).toBe(true)
  })

  it('returns role presentation by default', () => {
    const api = createSkeleton()
    expect(api.ariaProps.role).toBe('presentation')
  })

  it('defaults shape to text', () => {
    const api = createSkeleton()
    expect(api.dataAttributes['data-shape']).toBe('text')
  })

  it('sets data-shape to circular', () => {
    const api = createSkeleton({ shape: 'circular' })
    expect(api.dataAttributes['data-shape']).toBe('circular')
  })

  it('sets data-shape to rectangular', () => {
    const api = createSkeleton({ shape: 'rectangular' })
    expect(api.dataAttributes['data-shape']).toBe('rectangular')
  })

  it('sets data-shape to rounded', () => {
    const api = createSkeleton({ shape: 'rounded' })
    expect(api.dataAttributes['data-shape']).toBe('rounded')
  })

  it('defaults animate to true', () => {
    const api = createSkeleton()
    expect(api.dataAttributes['data-animate']).toBe('true')
  })

  it('sets data-animate to false when animate is false', () => {
    const api = createSkeleton({ animate: false })
    expect(api.dataAttributes['data-animate']).toBe('false')
  })
})

describe('skeletonVariants', () => {
  it('returns base classes by default', () => {
    const classes = skeletonVariants()
    expect(classes).toContain('animate-[pulse_var(--rfr-skeleton-duration,2s)')
    expect(classes).toContain('bg-[var(--rfr-skeleton-bg,')
  })

  it('returns text shape classes by default', () => {
    const classes = skeletonVariants()
    expect(classes).toContain('h-[var(--rfr-skeleton-text-height,1rem)]')
    expect(classes).toContain('w-full')
    expect(classes).toContain('rounded-[var(--rfr-skeleton-text-radius,calc(var(--radius)/2))]')
  })

  it('returns circular shape classes', () => {
    const classes = skeletonVariants({ shape: 'circular' })
    expect(classes).toContain('rounded-full')
  })

  it('returns rectangular shape classes', () => {
    const classes = skeletonVariants({ shape: 'rectangular' })
    expect(classes).toContain('rounded-none')
  })

  it('returns rounded shape classes', () => {
    const classes = skeletonVariants({ shape: 'rounded' })
    expect(classes).toContain('rounded-[var(--rfr-skeleton-radius,calc(var(--radius)-2px))]')
  })

  it('appends custom className', () => {
    const classes = skeletonVariants({ className: 'my-skeleton' })
    expect(classes).toContain('my-skeleton')
  })
})

describe('createSkeleton extended', () => {
  it('all 4 shapes produce different data-shape values', () => {
    const shapes = ['text', 'circular', 'rectangular', 'rounded'] as const
    const dataShapes = shapes.map(
      (shape) => createSkeleton({ shape }).dataAttributes['data-shape'],
    )
    // Each is unique
    expect(new Set(dataShapes).size).toBe(4)
  })

  it('animate=false sets data-animate to false', () => {
    const api = createSkeleton({ animate: false })
    expect(api.dataAttributes['data-animate']).toBe('false')
  })

  it('default shape is text', () => {
    const api = createSkeleton()
    expect(api.dataAttributes['data-shape']).toBe('text')
  })

  it('width and height props are accepted without error', () => {
    const api = createSkeleton({ width: 200, height: 100 })
    // createSkeleton only returns ariaProps and dataAttributes;
    // width/height are a React-level concern, but the constructor should not throw
    expect(api.ariaProps['aria-hidden']).toBe(true)
  })

  it('lines prop for text shape is accepted without error', () => {
    const api = createSkeleton({ shape: 'text', lines: 5 })
    expect(api.dataAttributes['data-shape']).toBe('text')
  })
})

describe('skeletonVariants extended', () => {
  it('all 4 shapes produce different class strings', () => {
    const shapes = ['text', 'circular', 'rectangular', 'rounded'] as const
    const classStrings = shapes.map((shape) => skeletonVariants({ shape }))
    // At least some differ (circular vs rectangular vs rounded vs text)
    const unique = new Set(classStrings)
    expect(unique.size).toBe(4)
  })

  it('circular shape has rounded-full', () => {
    expect(skeletonVariants({ shape: 'circular' })).toContain('rounded-full')
  })

  it('a circle needs one side only, and gives way to both', () => {
    expect(skeletonVariants({ shape: 'circular' })).toContain('[:where(&)]:aspect-square')
  })

  it('rectangular shape has rounded-none', () => {
    expect(skeletonVariants({ shape: 'rectangular' })).toContain('rounded-none')
  })

  it('rounded shape has the control corners', () => {
    expect(skeletonVariants({ shape: 'rounded' })).toContain('rounded-[var(--rfr-skeleton-radius,calc(var(--radius)-2px))]')
  })

  it('text shape has small corners', () => {
    const classes = skeletonVariants({ shape: 'text' })
    expect(classes).toContain('rounded-[var(--rfr-skeleton-text-radius,calc(var(--radius)/2))]')
  })
})

describe('skeleton looks', () => {
  it('stands still when animate is false and under reduced motion', () => {
    expect(skeletonVariants({ animate: 'false' })).not.toContain('animate-')
    expect(skeletonVariants()).toContain('motion-reduce:animate-none')
  })

  it('every custom property is read, with the declared fallback', () => {
    const all = [skeletonTextClass, skeletonVariants(), skeletonVariants({ shape: 'rounded' })].join(' ')
    for (const { variable, fallback } of Object.values(skeletonTokens.tokens)) {
      expect(all).toContain(`var(${variable},${fallback})`)
    }
  })
})
