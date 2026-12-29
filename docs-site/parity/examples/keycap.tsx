import { Keycap, KeyLegend } from '@refraction-ui/react-keycap'
import type { Examples } from '../main'

const row = 'flex flex-wrap items-center gap-3'
const words = ['Mod', 'Shift', 'Alt', 'Ctrl', 'Meta', 'Enter', 'Backspace', 'Delete', 'Escape', 'Tab', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'K']

const star = (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M5 12h14M12 5v14" />
  </svg>
)

const examples: Examples = {
  sizes: () => (
    <div className={row}>
      <Keycap size="sm" legend="K" platform="apple" />
      <Keycap legend="K" platform="apple" />
      <Keycap size="lg" legend="K" platform="apple" />
      <Keycap size="sm" legend="Enter" platform="other" />
      <Keycap legend="Enter" platform="other" />
      <Keycap size="lg" legend="Enter" platform="other" />
    </div>
  ),
  apple: () => (
    <div className={row}>
      {words.map((word) => (
        <Keycap key={word} legend={word} platform="apple" />
      ))}
    </div>
  ),
  other: () => (
    <div className={row}>
      {words.map((word) => (
        <Keycap key={word} legend={word} platform="other" />
      ))}
    </div>
  ),
  states: () => (
    <div className={row}>
      <Keycap legend="A" platform="other" />
      <Keycap legend="B" platform="other" pressed />
      <Keycap legend="C" platform="other" highlighted />
      <Keycap legend="D" platform="other" pressed highlighted />
      <Keycap size="lg" legend="Space" platform="other" minWidth={160} />
    </div>
  ),
  legends: () => (
    <div className={row}>
      <Keycap size="lg" legend={<KeyLegend word="Shift" side="right" platform="apple" />} />
      <Keycap size="lg" legend={<KeyLegend word="Mod" show="both" platform="apple" />} />
      <Keycap size="lg" legend={<KeyLegend word="Mod" show="word" side="left" platform="other" />} />
      <Keycap size="lg" legend={<KeyLegend word="Escape" show="both" platform="other" />} />
      <Keycap size="lg" legend={<KeyLegend word="Add" icon={star} platform="other" />} semanticLabel="Add a line" />
    </div>
  ),
  text: () => (
    <p style={{ fontSize: 14, lineHeight: '20px', margin: 0 }}>
      Press <Keycap size="sm" legend="Mod" platform="other" /> and <Keycap size="sm" legend="K" platform="other" /> to search.
    </p>
  ),
  rtl: () => (
    <div dir="rtl" className={row}>
      <Keycap size="lg" legend={<KeyLegend word="Shift" side="right" platform="apple" />} />
      <Keycap legend="ArrowLeft" platform="other" />
    </div>
  ),
}
export default examples
