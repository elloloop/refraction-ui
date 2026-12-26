import { describe, it, expect } from 'vitest'
import { touchTextClass } from '@refraction-ui/shared'
import { createSelect } from '../src/select.js'
import { selectTriggerVariants, selectContentVariants, selectItemVariants } from '../src/select.styles.js'

const testOptions = [
  { value: 'apple', label: 'Apple' },
  { value: 'banana', label: 'Banana' },
  { value: 'cherry', label: 'Cherry', disabled: true },
]

describe('createSelect', () => {
  it('returns interactive state by default', () => {
    const api = createSelect()
    expect(api.isInteractive).toBe(true)
  })

  it('defaults to closed', () => {
    const api = createSelect()
    expect(api.state.open).toBe(false)
  })

  it('sets trigger role to combobox', () => {
    const api = createSelect()
    expect(api.triggerProps.ariaProps.role).toBe('combobox')
  })

  it('sets content role to listbox', () => {
    const api = createSelect()
    expect(api.contentProps.ariaProps.role).toBe('listbox')
  })

  it('sets aria-expanded based on open state', () => {
    expect(createSelect({ open: false }).triggerProps.ariaProps['aria-expanded']).toBe(false)
    expect(createSelect({ open: true }).triggerProps.ariaProps['aria-expanded']).toBe(true)
  })

  it('sets trigger data-state based on open', () => {
    expect(createSelect({ open: false }).triggerProps.dataAttributes['data-state']).toBe('closed')
    expect(createSelect({ open: true }).triggerProps.dataAttributes['data-state']).toBe('open')
  })

  it('sets content data-state based on open', () => {
    expect(createSelect({ open: false }).contentProps.dataAttributes['data-state']).toBe('closed')
    expect(createSelect({ open: true }).contentProps.dataAttributes['data-state']).toBe('open')
  })

  it('resolves selected option', () => {
    const api = createSelect({ value: 'banana', options: testOptions })
    expect(api.state.selectedValue).toBe('banana')
    expect(api.state.selectedLabel).toBe('Banana')
  })

  it('returns undefined for unmatched value', () => {
    const api = createSelect({ value: 'grape', options: testOptions })
    expect(api.state.selectedValue).toBeUndefined()
    expect(api.state.selectedLabel).toBeUndefined()
  })

  it('defaults placeholder', () => {
    const api = createSelect()
    expect(api.state.placeholder).toBe('Select an option')
  })

  it('accepts custom placeholder', () => {
    const api = createSelect({ placeholder: 'Choose fruit' })
    expect(api.state.placeholder).toBe('Choose fruit')
  })

  it('disabled sets aria-disabled on trigger', () => {
    const api = createSelect({ disabled: true })
    expect(api.triggerProps.ariaProps['aria-disabled']).toBe(true)
    expect(api.isInteractive).toBe(false)
  })

  it('disabled sets data-disabled on trigger', () => {
    const api = createSelect({ disabled: true })
    expect(api.triggerProps.dataAttributes['data-disabled']).toBe('')
  })

  it('disabled blocks keyboard handlers', () => {
    const api = createSelect({ disabled: true })
    expect(api.triggerProps.keyboardHandlers['Enter']).toBeDefined()
    expect(api.triggerProps.keyboardHandlers[' ']).toBeDefined()
    expect(api.triggerProps.keyboardHandlers['ArrowDown']).toBeDefined()
    expect(api.triggerProps.keyboardHandlers['ArrowUp']).toBeDefined()
  })

  it('enabled has no blocking keyboard handlers', () => {
    const api = createSelect()
    expect(api.triggerProps.keyboardHandlers['Enter']).toBeUndefined()
  })

  it('generates unique ids', () => {
    const api = createSelect()
    expect(api.ids.trigger).toContain('select-trigger')
    expect(api.ids.content).toContain('select-content')
    expect(api.ids.trigger).not.toBe(api.ids.content)
  })

  it('trigger aria-controls points to content id', () => {
    const api = createSelect()
    expect(api.triggerProps.ariaProps['aria-controls']).toBe(api.ids.content)
  })
})

describe('createSelect - getOptionProps', () => {
  it('returns role option', () => {
    const api = createSelect({ value: 'apple', options: testOptions })
    const props = api.getOptionProps(testOptions[0])
    expect(props.ariaProps.role).toBe('option')
  })

  it('marks selected option with aria-selected', () => {
    const api = createSelect({ value: 'apple', options: testOptions })
    const props = api.getOptionProps(testOptions[0])
    expect(props.ariaProps['aria-selected']).toBe(true)
    expect(props.isSelected).toBe(true)
  })

  it('marks unselected option correctly', () => {
    const api = createSelect({ value: 'apple', options: testOptions })
    const props = api.getOptionProps(testOptions[1])
    expect(props.ariaProps['aria-selected']).toBe(false)
    expect(props.isSelected).toBe(false)
  })

  it('sets data-state checked for selected option', () => {
    const api = createSelect({ value: 'apple', options: testOptions })
    const props = api.getOptionProps(testOptions[0])
    expect(props.dataAttributes['data-state']).toBe('checked')
  })

  it('disabled option sets aria-disabled', () => {
    const api = createSelect({ options: testOptions })
    const props = api.getOptionProps(testOptions[2])
    expect(props.ariaProps['aria-disabled']).toBe(true)
    expect(props.dataAttributes['data-disabled']).toBe('')
  })

  it('non-disabled option has no aria-disabled', () => {
    const api = createSelect({ options: testOptions })
    const props = api.getOptionProps(testOptions[0])
    expect(props.ariaProps['aria-disabled']).toBeUndefined()
    expect(props.dataAttributes['data-disabled']).toBeUndefined()
  })
})

describe('selectTriggerVariants', () => {
  it('returns base trigger classes', () => {
    const classes = selectTriggerVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('border-[color:var(--rfr-select-border,hsl(var(--input)))]')
    expect(classes).toContain('rounded-[var(--rfr-select-radius,calc(var(--radius)-2px))]')
  })

  it('default size is as high as an input', () => {
    expect(selectTriggerVariants({ size: 'default' })).toContain('h-[var(--rfr-select-height,var(--input-height,2.5rem))]')
  })

  it('sm size is 8px lower', () => {
    expect(selectTriggerVariants({ size: 'sm' })).toContain('h-[var(--rfr-select-height-sm,calc(var(--input-height,2.5rem)-0.5rem))]')
  })

  it('lg size is 4px higher', () => {
    expect(selectTriggerVariants({ size: 'lg' })).toContain('h-[var(--rfr-select-height-lg,calc(var(--input-height,2.5rem)+0.25rem))]')
  })
})

describe('selectTriggerVariants while invalid', () => {
  it('keeps the outline of an error under the pointer', () => {
    const classes = selectTriggerVariants().split(' ')
    expect(classes.some((name) => name.startsWith('aria-[invalid=true]:border-'))).toBe(true)
    // The outline under the pointer would be the stronger rule.
    const hovered = classes.filter((name) => name.includes('border-hover'))
    expect(hovered).toHaveLength(1)
    expect(hovered[0]).toContain(':not([aria-invalid=true])')
  })
})

describe('the direction of the text', () => {
  it('says where the list lies and where words start', () => {
    const classes = [selectTriggerVariants(), selectContentVariants(), selectItemVariants()].join(' ').split(' ')
    expect(classes).toEqual(
      expect.arrayContaining(['start-0', 'data-[align=end]:start-auto', 'data-[align=end]:end-0', 'text-start']),
    )
    expect(classes.filter((name) => /(^|:)(left|right|text-left)(-|$)/.test(name))).toEqual([])
  })
})

describe('selectContentVariants', () => {
  it('returns base content classes', () => {
    const classes = selectContentVariants()
    expect(classes).toContain('rounded-[var(--rfr-menu-radius,var(--card-radius,var(--radius)))]')
    expect(classes).toContain('border-[color:var(--rfr-menu-border,hsl(var(--border)))]')
    expect(classes).toContain('[box-shadow:var(--rfr-menu-shadow,var(--dropdown-shadow,var(--shadow-md)))]')
  })
})

describe('selectItemVariants', () => {
  it('returns base item classes', () => {
    const classes = selectItemVariants()
    expect(classes).toContain('cursor-default')
    expect(classes).toContain('select-none')
  })

  it('selected true is heavier, and has no second fill', () => {
    const classes = selectItemVariants({ selected: 'true' })
    expect(classes.split(' ')).toContain('font-medium')
    expect(classes).not.toContain('bg-accent/50')
  })
})

describe('selectTriggerVariants on a touch screen', () => {
  it('has text as large as that of the fields beside it', () => {
    for (const size of ['sm', 'default', 'lg'] as const) expect(selectTriggerVariants({ size }).split(' ')).toContain(touchTextClass)
    expect(selectTriggerVariants({ size: 'sm' }).split(' ')).toContain(
      '[--typed-text-size:var(--rfr-select-font-size-sm,var(--font-size-xs,0.75rem))]',
    )
    expect(selectTriggerVariants().split(' ')).toContain(
      '[--typed-text-size:var(--rfr-select-font-size,var(--font-size-sm,0.875rem))]',
    )
  })
})
