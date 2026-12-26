import { DatePicker, createDefaultDatePresets } from '@refraction-ui/react-date-picker'
import { astroOnly, type Pair } from '../to-astro'

const AstroDatePicker = astroOnly('DatePicker')
const day = new Date(2026, 5, 18)
const last = new Date(2026, 6, 31)
const presets = createDefaultDatePresets()

/** Astro takes the dates as text, and the browser of the reader knows what today is and how to write it. */
export default {
  react: <DatePicker id="due" aria-label="Due" locale="en-GB" className="w-full" value={day} minDate={day} maxDate={last} today={day} presets={presets} />,
  astro: (
    <AstroDatePicker
      id="due"
      aria-label="Due"
      locale="en-GB"
      className="w-full"
      value={day.toISOString()}
      minDate={day.toISOString()}
      maxDate={last.toISOString()}
      presets={presets}
    />
  ),
} satisfies Pair
