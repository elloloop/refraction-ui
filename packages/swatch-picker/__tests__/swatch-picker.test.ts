import { describe, expect, it } from 'vitest'
import { chosenSwatch, swatchPickerVariants, swatchVariants, type SwatchOption } from '../src/index.js'

const options: SwatchOption<'gray' | 'red'>[] = [
  { value: 'gray', label: 'Gray', swatchClassName: 'bg-muted-foreground' },
  { value: 'red', label: 'Red', swatchClassName: 'bg-destructive' },
]

describe('chosenSwatch', () => {
  it('is the option with the value', () => {
    expect(chosenSwatch(options, 'red')?.label).toBe('Red')
  })

  it('is the first option when no option has the value, and nothing when there are none', () => {
    expect(chosenSwatch(options, 'pink' as 'red')?.label).toBe('Gray')
    expect(chosenSwatch([], 'red')).toBeUndefined()
  })
})

describe('swatch classes', () => {
  it('rings the chosen swatch alone', () => {
    expect(swatchVariants({ chosen: 'true' })).toContain('[outline:var(--rfr-swatch-picker-ring-width,2px)_solid_var(--rfr-swatch-picker-border-checked,hsl(var(--foreground)))]')
    expect(swatchVariants({ chosen: 'false' })).not.toContain('[outline:var(--rfr-swatch-picker-ring-width,2px)_solid_var(--rfr-swatch-picker-border-checked,hsl(var(--foreground)))]')
    expect(swatchVariants()).toContain('rounded-[var(--rfr-swatch-picker-radius,var(--radius-pill,9999px))]')
  })

  it('lays the swatches out in a row that wraps', () => {
    expect(swatchPickerVariants()).toContain('flex-wrap')
  })
})
