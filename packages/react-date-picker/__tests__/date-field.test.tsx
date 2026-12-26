import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { DatePicker, type DatePickerProps } from '../src/date-picker.js'
import { createDefaultDatePresets } from '../src/index.js'

// SSR suite of the field with our own calendar: structure and attributes.

const render = (props: DatePickerProps = {}) => renderToString(React.createElement(DatePicker, props))

/** The attributes of the field itself. */
const field = (html: string) => html.match(/<input[^>]*role="combobox"[^>]*>/)?.[0] ?? ''

describe('DatePicker with our calendar', () => {
  it('renders a text field that opens a calendar', () => {
    const html = render()
    expect(field(html)).toContain('type="text"')
    expect(field(html)).toContain('aria-haspopup="dialog"')
    expect(field(html)).toContain('aria-expanded="false"')
    expect(field(html)).toContain('border-[color:var(--rfr-date-picker-border,hsl(var(--input)))]')
    expect(html).toMatch(/<button[^>]* aria-label="Choose date"/)
  })

  it('has no calendar until it opens', () => {
    const html = render({ presets: createDefaultDatePresets() })
    expect(html).not.toContain('role="dialog"')
    expect(html).not.toContain('role="grid"')
    expect(html).not.toContain('role="group"')
    expect(field(html)).not.toContain('aria-controls')
  })

  it('shows the date in the form of the locale', () => {
    const value = new Date(2024, 2, 15, 9, 30)
    expect(field(render({ value }))).toContain('value="03/15/2024"')
    expect(field(render({ value, locale: 'de' }))).toContain('value="15.03.2024"')
    expect(field(render({ value, showTime: true }))).toContain('value="03/15/2024 9:30 AM"')
    expect(field(render({ value, showTime: true, locale: 'en-GB' }))).toContain('value="15/03/2024 09:30"')
  })

  it('shows the date in a custom format, and nothing beside it', () => {
    const html = render({ value: new Date(2024, 2, 15, 9, 30), showTime: true, format: 'DD/MM/YYYY HH:mm' })
    expect(field(html)).toContain('value="15/03/2024 09:30"')
    expect(html).not.toContain('<span')
  })

  it('writes the date with a function of yours, and types it as before', () => {
    const formatDate = (date: Date) => date.toLocaleDateString('en-GB', { dateStyle: 'long' })
    const value = new Date(2024, 2, 15)
    expect(field(render({ value, formatDate }))).toContain('value="15 March 2024"')
    expect(field(render({ value, formatDate, format: 'DD/MM/YYYY' }))).toContain('value="15 March 2024"')
    expect(field(render({ formatDate }))).toContain('placeholder="MM/DD/YYYY"')
    // The browser has its own form of a date.
    expect(render({ value, formatDate, native: true })).toContain('>15 March 2024</span>')
  })

  it('says how to write a date while it is empty', () => {
    expect(field(render())).toContain('placeholder="MM/DD/YYYY"')
    expect(field(render())).toContain('value=""')
    expect(field(render({ locale: 'de' }))).toContain('placeholder="TT.MM.JJJJ"')
    expect(field(render({ placeholder: 'Pick a date' }))).toContain('placeholder="Pick a date"')
  })

  it('starts with a default value', () => {
    expect(field(render({ defaultValue: new Date(2024, 2, 15) }))).toContain('value="03/15/2024"')
  })

  it('submits what a native date field does', () => {
    const value = new Date(2024, 2, 15, 9, 30)
    const submitted = (props: DatePickerProps) => render({ name: 'due', ...props }).match(/<input type="hidden"[^>]*>/)?.[0]
    expect(submitted({ value })).toBe('<input type="hidden" name="due" value="2024-03-15"/>')
    expect(submitted({ value, showTime: true })).toContain('value="2024-03-15T09:30"')
    expect(submitted({ value, form: 'task', disabled: true })).toBe('<input type="hidden" form="task" disabled="" name="due" value="2024-03-15"/>')
    expect(submitted({})).toContain('value=""')
    expect(field(render({ name: 'due' }))).not.toContain('name=')
    expect(render()).not.toContain('type="hidden"')
  })

  it('is disabled with its button', () => {
    const html = render({ disabled: true })
    expect(field(html)).toContain(' disabled=""')
    expect(html.match(/<button[^>]*>/)?.[0]).toContain(' disabled=""')
  })

  it('marks an empty date and a read-only one', () => {
    expect(field(render())).toContain('data-empty=""')
    expect(field(render())).not.toContain('data-readonly="')
    const filled = render({ value: new Date(2024, 2, 15), readOnly: true })
    expect(field(filled)).not.toContain('data-empty="')
    expect(field(filled)).toContain('data-readonly=""')
    expect(field(filled)).toContain('readOnly=""')
    expect(filled.match(/<button[^>]*>/)?.[0]).toContain(' disabled=""')
  })

  it('gives the class and the style to the box around the field', () => {
    const html = render({ className: 'my-picker', style: { maxWidth: 200 } })
    expect(html).toMatch(/^<div class="[^"]*my-picker" style="max-width:200px">/)
    expect(field(html)).not.toContain('my-picker')
  })

  it('gives the attributes of an input to the field', () => {
    const html = render({ id: 'due', 'aria-label': 'Start date', required: true, 'aria-describedby': 'hint', 'aria-invalid': true })
    for (const attribute of ['id="due"', 'aria-label="Start date"', 'required=""', 'aria-describedby="hint"', 'aria-invalid="true"'])
      expect(field(html)).toContain(attribute)
  })

  it('has an id of its own only for presets to point at', () => {
    expect(field(render())).not.toContain(' id=')
    expect(field(render({ presets: createDefaultDatePresets() }))).toContain(' id=')
    expect(field(render({ presets: createDefaultDatePresets(), id: 'due' }))).toContain(' id="due"')
  })

  it('names its button in the words given', () => {
    expect(render({ labels: { chooseDate: 'Elegir fecha' } })).toContain('aria-label="Elegir fecha"')
  })
})
