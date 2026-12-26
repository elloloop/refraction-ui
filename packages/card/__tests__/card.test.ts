import { describe, it, expect } from 'vitest'
import {
  createCard,
  createCardHeader,
  createCardTitle,
  createCardDescription,
  createCardContent,
  createCardFooter,
} from '../src/card.js'
import {
  cardVariants,
  cardHeaderVariants,
  cardTitleVariants,
  cardDescriptionVariants,
  cardContentVariants,
  cardFooterVariants,
} from '../src/card.styles.js'

describe('createCard', () => {
  it('returns data-slot of card', () => {
    const api = createCard()
    expect(api.dataAttributes['data-slot']).toBe('card')
  })

  it('returns empty ariaProps by default', () => {
    const api = createCard()
    expect(api.ariaProps.role).toBeUndefined()
  })

  it('sets role when provided', () => {
    const api = createCard({ role: 'region' })
    expect(api.ariaProps.role).toBe('region')
  })
})

describe('createCardHeader', () => {
  it('returns data-slot of card-header', () => {
    const api = createCardHeader()
    expect(api.dataAttributes['data-slot']).toBe('card-header')
  })
})

describe('createCardTitle', () => {
  it('returns data-slot of card-title', () => {
    const api = createCardTitle()
    expect(api.dataAttributes['data-slot']).toBe('card-title')
  })
})

describe('createCardDescription', () => {
  it('returns data-slot of card-description', () => {
    const api = createCardDescription()
    expect(api.dataAttributes['data-slot']).toBe('card-description')
  })
})

describe('createCardContent', () => {
  it('returns data-slot of card-content', () => {
    const api = createCardContent()
    expect(api.dataAttributes['data-slot']).toBe('card-content')
  })
})

describe('createCardFooter', () => {
  it('returns data-slot of card-footer', () => {
    const api = createCardFooter()
    expect(api.dataAttributes['data-slot']).toBe('card-footer')
  })
})

describe('cardVariants', () => {
  it('returns base card classes', () => {
    const classes = cardVariants()
    expect(classes).toContain('rounded-[var(--rfr-card-radius,var(--card-radius,var(--radius)))]')
    expect(classes).toContain('border-[color:var(--rfr-card-border,hsl(var(--border)))]')
    expect(classes).toContain('bg-[var(--rfr-card-bg,hsl(var(--card)))]')
    expect(classes).toContain('text-[color:var(--rfr-card-fg,hsl(var(--card-foreground)))]')
    expect(classes).toContain('[box-shadow:var(--rfr-card-shadow,var(--card-shadow,var(--shadow-sm)))]')
  })

  it('default padding is none (no p-* class added)', () => {
    const classes = cardVariants()
    expect(classes).not.toContain('--rfr-card-padding')
    expect(classes).not.toMatch(/\bp-/)
  })

  it('padding default adds the room of a card', () => {
    const classes = cardVariants({ padding: 'default' })
    expect(classes).toContain('p-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
  })

  it('padding compact adds two thirds of it', () => {
    const classes = cardVariants({ padding: 'compact' })
    expect(classes).toContain('p-[var(--rfr-card-padding-compact,calc(var(--card-padding,1.5rem)/1.5))]')
  })

  it('appends custom className', () => {
    const classes = cardVariants({ className: 'my-card' })
    expect(classes).toContain('my-card')
  })
})

describe('cardHeaderVariants', () => {
  it('returns header classes', () => {
    const classes = cardHeaderVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('flex-col')
    expect(classes).toContain('p-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
  })
})

describe('cardTitleVariants', () => {
  it('returns default title classes', () => {
    const classes = cardTitleVariants()
    expect(classes).toContain('[font-weight:var(--rfr-card-title-font-weight,var(--heading-weight,600))]')
    expect(classes).toContain('text-[length:var(--rfr-card-title-font-size,var(--font-size-xl,1.25rem))]')
  })

  it('sm size returns the small title', () => {
    const classes = cardTitleVariants({ size: 'sm' })
    expect(classes).toContain('text-[length:var(--rfr-card-title-font-size-sm,var(--font-size-base,1rem))]')
  })

  it('lg size returns the large title', () => {
    const classes = cardTitleVariants({ size: 'lg' })
    expect(classes).toContain('text-[length:var(--rfr-card-title-font-size-lg,var(--font-size-2xl,1.5rem))]')
  })
})

describe('cardDescriptionVariants', () => {
  it('returns description classes', () => {
    const classes = cardDescriptionVariants()
    expect(classes).toContain('text-[length:var(--rfr-card-description-font-size,var(--font-size-sm,0.875rem))]')
    expect(classes).toContain('text-[color:var(--rfr-card-description-fg,hsl(var(--muted-foreground)))]')
  })
})

describe('cardContentVariants', () => {
  it('returns content classes', () => {
    const classes = cardContentVariants()
    expect(classes).toContain('px-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(classes).toContain('pb-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(classes).toContain('[:where(&:first-child)]:pt-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
  })
})

describe('cardFooterVariants', () => {
  it('lets buttons that do not fit go on to the next line', () => {
    expect(cardFooterVariants()).toContain('flex-wrap')
  })

  it('returns footer classes', () => {
    const classes = cardFooterVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('items-center')
    expect(classes).toContain('px-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(classes).toContain('pb-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
    expect(classes).toContain('[:where(&:first-child)]:pt-[var(--rfr-card-padding,var(--card-padding,1.5rem))]')
  })
})
