import { Field } from '@refraction-ui/react-field'
import { Slider } from '@refraction-ui/react-slider'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col gap-4'

const ends = (low: string, high: string) => (
  <div className="flex justify-between" style={{ fontSize: 14, lineHeight: '20px' }}>
    <span>{low}</span>
    <span>{high}</span>
  </div>
)

const examples: Examples = {
  basic: () => (
    <div className={column}>
      <Slider aria-label="Volume" defaultValue={40} />
      {ends('Quiet', 'Loud')}
    </div>
  ),
  ends: () => (
    <div className={column}>
      <Slider aria-label="Lowest" defaultValue={0} />
      <Slider aria-label="Highest" defaultValue={100} />
      {ends('None', 'All')}
    </div>
  ),
  stepped: () => (
    <div className={column}>
      <Slider aria-label="Quarters" defaultValue={50} step={25} />
      {ends('None', 'All')}
    </div>
  ),
  disabled: () => (
    <div className={column}>
      <Slider aria-label="Locked" defaultValue={60} disabled />
      {ends('Quiet', 'Loud')}
    </div>
  ),
  field: () => (
    <div className={column}>
      <Field label="Brightness" hint="How bright the screen is.">
        <Slider defaultValue={70} />
      </Field>
      {ends('Dim', 'Bright')}
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <Slider aria-label="עוצמה" defaultValue={30} />
      {ends('שקט', 'חזק')}
    </div>
  ),
}

export default examples
