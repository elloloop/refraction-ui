import * as React from 'react'
import { Field } from '@refraction-ui/react-field'
import { SwatchPicker } from '@refraction-ui/react-swatch-picker'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-4'

const colours = [
  { value: 'teal', label: 'Teal', color: '#0f766e' },
  { value: 'amber', label: 'Amber', color: '#f59e0b' },
  { value: 'rose', label: 'Rose', color: '#e11d48' },
  { value: 'violet', label: 'Violet', color: '#7c3aed' },
]

const edges = [
  { value: 'white', label: 'White', color: '#ffffff' },
  { value: 'yellow', label: 'Yellow', color: '#fde047' },
  { value: 'grey', label: 'Grey', color: '#808080' },
  { value: 'black', label: 'Black', color: '#000000' },
]

const many = Array.from({ length: 12 }, (_, index) => ({
  value: `shade${index + 1}`,
  label: `Shade ${index + 1}`,
  color: colours[index % colours.length].color,
}))

function Picker({ start, options = colours, disabled, name }: { start: string; options?: typeof colours; disabled?: boolean; name?: string }) {
  const [value, setValue] = React.useState(start)
  return <SwatchPicker label={name ?? 'Colour'} options={options} value={value} onChange={setValue} disabled={disabled} />
}

const examples: Examples = {
  basic: () => (
    <div className={column}>
      <Picker start="teal" />
    </div>
  ),
  edges: () => (
    <div className={column}>
      <Picker name="White chosen" start="white" options={edges} />
      <Picker name="Yellow chosen" start="yellow" options={edges} />
      <Picker name="Grey chosen" start="grey" options={edges} />
      <Picker name="Black chosen" start="black" options={edges} />
    </div>
  ),
  unknown: () => (
    <div className={column}>
      <Picker start="none" />
    </div>
  ),
  disabled: () => (
    <div className={column}>
      <Picker start="rose" disabled />
    </div>
  ),
  many: () => (
    <div className={column}>
      <Picker start="shade2" options={many} />
    </div>
  ),
  field: () => (
    <div className="w-80 max-w-full">
      <Field label="Label colour" hint="Shown on every card.">
        <Picker start="amber" />
      </Field>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Picker name="צבע" start="teal" />
    </div>
  ),
}

export default examples
