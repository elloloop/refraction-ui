import { MarqueeStrip } from '@refraction-ui/react-marquee-strip'
import type { Examples } from '../main'

const places = ['Harbour Kitchen', 'Café Lumen', 'The Long Table']
const many = [...places, 'North Pier', 'Ada’s Corner', 'The Analytical Engine', 'Compiler Street Bakery', 'Difference Hall']
const box = 'w-[340px]'

const examples: Examples = {
  still: () => <div className={box}><MarqueeStrip label="Poured at" items={places} /></div>,
  bare: () => <div className={box}><MarqueeStrip items={places} /></div>,
  long: () => <MarqueeStrip label="Poured at" items={many} />,
  moving: () => <div className={box}><MarqueeStrip scroll items={many} /></div>,
  short: () => <div className={box}><MarqueeStrip scroll label="Poured at" items={['Café Lumen', 'North Pier']} /></div>,
  empty: () => <div className={box}><MarqueeStrip label="Poured at" items={[]} /></div>,
  rtl: () => <div dir="rtl" className={box}><MarqueeStrip label="Poured at" items={places} /></div>,
}
export default examples
